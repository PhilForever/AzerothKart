#!/usr/bin/env python3
"""Publish a version: the checks before it, its release notes, and the upload
of the built package to CurseForge. The release workflow
(.github/workflows/release.yml) runs these after scripts/build_release.py;
each can also be run by hand.

    python scripts/publish_release.py check v1.0.1       # the tag, Core.lua, both TOCs and the notes agree
    python scripts/publish_release.py notes 1.0.1        # that version's notes (Markdown)
    python scripts/publish_release.py notes 1.0.1 --github   # the same with the install steps under them
    python scripts/publish_release.py curseforge release/AzerothKart-1.0.1.zip [--dry-run]
    python scripts/publish_release.py curseforge-check   # token, project and game version; uploads nothing

CurseForge needs two things the repository does not hold: the API token,
read from the environment variable CF_API_KEY (a repository secret on
GitHub; never printed), and the project's number, from CURSEFORGE_PROJECT_ID
or the TOC's `## X-Curse-Project-ID:`. The file is tagged with the game
version CurseForge lists for the TOC's interface number (16001 is 1.60.1,
WoW Forever). With --dry-run nothing is uploaded; with a token set, the
game version is still looked up, which also proves the token works.

Standard library only. Nothing here builds the package or runs the game.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import urllib.error
import urllib.request
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NAME = "AzerothKart"
TITLE = "Azeroth Kart"
API = "https://wow.curseforge.com"
# CurseForge's game version type for WoW Forever, as the BigWigs packager maps
# interface 16xxx. Preferred when more than one game version has the name.
FOREVER_TYPE = 88568
TOKEN_ENV = "CF_API_KEY"
PROJECT_ENV = "CURSEFORGE_PROJECT_ID"
AGENT = "AzerothKart-release/1 (+https://github.com/PhilForever/AzerothKart)"

GITHUB_FOOTER = """
## Install

1. Download `{archive}` below.
2. Extract it into `World of Warcraft\\_forever_\\Interface\\AddOns\\`, so that the path ends in `Interface\\AddOns\\AzerothKart\\AzerothKart.toc`.
3. Restart the game completely. On the character screen, open **AddOns** and make sure **Azeroth Kart** is ticked for the character you play.

Azeroth Kart is a fan-made addon, not affiliated with or endorsed by Blizzard Entertainment.
"""


def addon(root: Path) -> Path:
    return root / "addon" / NAME


def toc_fields(path: Path) -> dict[str, str]:
    """The `## Field: value` lines of a TOC."""
    fields = {}
    for line in path.read_text("utf-8").splitlines():
        found = re.match(r"^## ([^:]+):[ \t]*(.*?)[ \t]*$", line)
        if found:
            fields[found.group(1)] = found.group(2)
    return fields


def version(root: Path) -> str:
    """The addon's version: Core.lua's AK.version, which both TOCs must repeat."""
    core = (addon(root) / "Core.lua").read_text("utf-8")
    found = re.search(r'^AK\.version = "(\d+\.\d+\.\d+)"$', core, re.M)
    if not found:
        raise SystemExit("Core.lua: AK.version not found")
    number = found.group(1)
    tocs = sorted(addon(root).glob("*.toc"))
    if not tocs:
        raise SystemExit(f"{addon(root)}: no TOC")
    for toc in tocs:
        if toc_fields(toc).get("Version") != number:
            raise SystemExit(f"{toc.name}: '## Version' is not {number}, Core.lua's AK.version")
    return number


def notes(root: Path, number: str) -> str:
    """That version's section of docs/release/CHANGELOG.md, without its heading."""
    text = (root / "docs" / "release" / "CHANGELOG.md").read_text("utf-8")
    found = re.search(rf"^## {re.escape(number)}(?:[ \t][^\n]*)?\n(.*?)(?=^## |\Z)", text, re.M | re.S)
    if not found:
        raise SystemExit(f"docs/release/CHANGELOG.md has no section '## {number}': write the players' notes first")
    body = found.group(1).strip()
    if not body:
        raise SystemExit(f"docs/release/CHANGELOG.md: the section '## {number}' is empty")
    return body + "\n"


def check(root: Path, tag: str) -> str:
    """The version a tag publishes, after checking that everything agrees."""
    number = version(root)
    if tag != f"v{number}":
        raise SystemExit(f"The tag {tag} does not match the addon's version {number}: tag v{number}, "
                         "or change AK.version and both TOCs")
    notes(root, number)
    return number


def game_version_names(root: Path) -> list[str]:
    """CurseForge's names for the TOC's interface numbers: 16001 is 1.60.1."""
    raw = toc_fields(addon(root) / f"{NAME}.toc").get("Interface", "")
    names = []
    for part in raw.split(","):
        part = part.strip()
        if not part.isdigit():
            raise SystemExit(f"{NAME}.toc: '## Interface: {raw}' is not a list of interface numbers")
        number = int(part)
        names.append(f"{number // 10000}.{number // 100 % 100}.{number % 100}")
    return names


def pick_game_versions(listed, names: list[str]) -> list[int]:
    """The id of each named game version in CurseForge's list. A name must
    be there once, or once under the Forever type; anything else is refused
    rather than guessed."""
    if not isinstance(listed, list):
        raise SystemExit("CurseForge's list of game versions is not a list")
    ids = []
    for name in names:
        found = [entry for entry in listed if isinstance(entry, dict) and entry.get("name") == name]
        forever = [entry for entry in found if entry.get("gameVersionTypeID") == FOREVER_TYPE]
        chosen = forever or found
        if len(chosen) != 1 or not isinstance(chosen[0].get("id"), int):
            seen = ", ".join(f"id {entry.get('id')} of type {entry.get('gameVersionTypeID')}" for entry in found) or "none"
            raise SystemExit(f"CurseForge lists {len(found)} game version(s) named {name} ({seen}); "
                             f"expected one, of type {FOREVER_TYPE} (WoW Forever)")
        ids.append(chosen[0]["id"])
    return ids


def call(url: str, token: str, data: bytes | None = None, content_type: str | None = None, timeout: float = 60):
    """One request to CurseForge's API; its JSON answer. The token travels in
    a header and is kept out of every message."""
    request = urllib.request.Request(url, data=data, method="GET" if data is None else "POST")
    request.add_header("X-Api-Token", token)
    request.add_header("Accept", "application/json")
    request.add_header("User-Agent", AGENT)
    if content_type:
        request.add_header("Content-Type", content_type)
    try:
        with urllib.request.urlopen(request, timeout=timeout) as answer:
            body = answer.read()
    except urllib.error.HTTPError as error:
        detail = error.read(2000).decode("utf-8", "replace").replace(token, "<token>").strip()
        raise SystemExit(f"CurseForge answered {error.code} {error.reason} to {url}: {detail or '(no message)'}") from None
    except (urllib.error.URLError, TimeoutError, OSError) as error:
        reason = getattr(error, "reason", error)
        raise SystemExit(f"CurseForge could not be reached at {url}: {reason}") from None
    if not body:
        return None
    try:
        return json.loads(body.decode("utf-8"))
    except ValueError:
        raise SystemExit(f"CurseForge answered {url} with something that is not JSON: {body[:200]!r}") from None


def multipart(fields: list[tuple[str, str]], file_field: str, path: Path) -> tuple[bytes, str]:
    """A multipart/form-data body: the text fields, then the file."""
    boundary = "AzerothKart-" + uuid.uuid4().hex
    parts = [f'--{boundary}\r\nContent-Disposition: form-data; name="{name}"\r\n\r\n'.encode() + value.encode("utf-8") + b"\r\n"
             for name, value in fields]
    parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{file_field}"; filename="{path.name}"\r\n'
                 "Content-Type: application/zip\r\n\r\n".encode() + path.read_bytes() + b"\r\n")
    parts.append(f"--{boundary}--\r\n".encode())
    return b"".join(parts), f"multipart/form-data; boundary={boundary}"


def project_number(root: Path) -> str:
    """The CurseForge project's number: the environment's, or the TOCs' (which must agree)."""
    number = os.environ.get(PROJECT_ENV, "").strip()
    if number:
        return number
    found = {toc.name: toc_fields(toc).get("X-Curse-Project-ID", "").strip() for toc in sorted(addon(root).glob("*.toc"))}
    if len(set(found.values())) > 1:
        raise SystemExit(f"The TOCs name different CurseForge projects: {found}")
    return next(iter(found.values()), "")


def summary(line: str) -> None:
    """A line in the GitHub Actions run summary, when there is one."""
    path = os.environ.get("GITHUB_STEP_SUMMARY")
    if path:
        with open(path, "a", encoding="utf-8") as out:
            out.write(line + "\n")


def curseforge(root: Path, archive: Path, api: str = API, dry_run: bool = False) -> int:
    number = version(root)
    if archive.name != f"{NAME}-{number}.zip":
        raise SystemExit(f"{archive.name} is not the package of version {number} ({NAME}-{number}.zip)")
    if not archive.is_file():
        raise SystemExit(f"{archive}: no such file; build it with scripts/build_release.py")
    token = os.environ.get(TOKEN_ENV, "").strip()
    project = project_number(root)
    names = game_version_names(root)
    metadata = {"changelog": notes(root, number), "changelogType": "markdown",
                "displayName": f"{TITLE} {number}", "releaseType": "release"}
    if not dry_run:
        if not token:
            raise SystemExit(f"{TOKEN_ENV} is not set: on GitHub, add the CurseForge API token as the repository "
                             f"secret {TOKEN_ENV} (Settings, Secrets and variables, Actions)")
        if not project.isdigit():
            raise SystemExit(f"No CurseForge project number: add '## X-Curse-Project-ID: <number>' to both TOCs, "
                             f"or set {PROJECT_ENV}")
    if token:
        metadata["gameVersions"] = pick_game_versions(call(f"{api}/api/game/versions", token), names)
    if dry_run:
        shown = dict(metadata, changelog=f"<{len(metadata['changelog'])} characters from docs/release/CHANGELOG.md>")
        print(f"Dry run, nothing uploaded. Would send {archive.name} ({archive.stat().st_size:,} bytes) "
              f"to CurseForge project {project or '(none set)'} for game version {', '.join(names)}"
              f"{'' if token else ' (not looked up: no token)'}:")
        print(json.dumps(shown, indent=1))
        return 0
    body, content_type = multipart([("metadata", json.dumps(metadata))], "file", archive)
    answer = call(f"{api}/api/projects/{project}/upload-file", token, body, content_type, timeout=900)
    file_id = answer.get("id") if isinstance(answer, dict) else None
    if not isinstance(file_id, int):
        raise SystemExit(f"CurseForge took the upload but gave no file id: {answer!r}")
    line = (f"Uploaded {archive.name} to CurseForge project {project} as file {file_id}, game version "
            f"{', '.join(names)}, release. It shows on the project's Files page once CurseForge has processed it.")
    print(line)
    summary(line)
    return 0


def curseforge_check(root: Path, api: str = API) -> int:
    """Uploads nothing: proves the token works, names the project and finds
    the game version a release would be tagged with."""
    token = os.environ.get(TOKEN_ENV, "").strip()
    if not token:
        raise SystemExit(f"{TOKEN_ENV} is not set: on GitHub, add the CurseForge API token as the repository "
                         f"secret {TOKEN_ENV} (Settings, Secrets and variables, Actions)")
    project = project_number(root)
    if not project.isdigit():
        raise SystemExit(f"No CurseForge project number: add '## X-Curse-Project-ID: <number>' to both TOCs, "
                         f"or set {PROJECT_ENV}")
    names = game_version_names(root)
    ids = pick_game_versions(call(f"{api}/api/game/versions", token), names)
    line = (f"CurseForge setup ready: the token works, the project is {project}, and a release of this TOC is "
            f"tagged with game version {', '.join(f'{name} (id {gid})' for name, gid in zip(names, ids))}. Nothing was uploaded.")
    print(line)
    summary(line)
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", default=str(ROOT), help="the repository to read (default: this one)")
    commands = parser.add_subparsers(dest="command", required=True)
    checking = commands.add_parser("check", help="check a tag against the addon's version and notes")
    checking.add_argument("tag")
    noting = commands.add_parser("notes", help="print a version's release notes")
    noting.add_argument("version")
    noting.add_argument("--github", action="store_true", help="add the install steps under the notes")
    uploading = commands.add_parser("curseforge", help="upload a built package to CurseForge")
    uploading.add_argument("archive")
    uploading.add_argument("--dry-run", action="store_true", help="upload nothing; look the game version up if a token is set")
    uploading.add_argument("--api", default=API, help=argparse.SUPPRESS)
    setup = commands.add_parser("curseforge-check", help="check the token, project and game version; upload nothing")
    setup.add_argument("--api", default=API, help=argparse.SUPPRESS)
    args = parser.parse_args(argv)
    root = Path(args.root)
    if args.command == "check":
        print(f"version={check(root, args.tag)}")
        return 0
    if args.command == "notes":
        text = notes(root, args.version)
        if args.github:
            text += GITHUB_FOOTER.format(archive=f"{NAME}-{args.version}.zip")
        sys.stdout.write(text)
        return 0
    if args.command == "curseforge-check":
        return curseforge_check(root, args.api)
    return curseforge(root, Path(args.archive), args.api, args.dry_run)


if __name__ == "__main__":
    sys.exit(main())
