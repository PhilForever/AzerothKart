"""scripts/publish_release.py: the release checks, the notes, and the CurseForge
upload against a stand-in server on this machine. Standard library only; no
request leaves the machine."""
import contextlib
import io
import json
import os
import re
import sys
import tempfile
import threading
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
import publish_release as publish  # noqa: E402

TOKEN = "test-token-7f3a9c"
VERSIONS = [
    {"id": 11001, "gameVersionTypeID": 517, "name": "12.0.7", "slug": "12-0-7"},
    {"id": 11002, "gameVersionTypeID": 67408, "name": "1.15.8", "slug": "1-15-8"},
    {"id": 14444, "gameVersionTypeID": publish.FOREVER_TYPE, "name": "1.60.1", "slug": "1-60-1"},
]
NOTES = """# Azeroth Kart: release notes

Intro.

## 1.0.1 (2026-12-21)

- A fix.
- Another.

## 1.0.0

The first public release.
"""


def tree(base: Path, version="1.0.1", toc_versions=None, interface="16001", project="1234567", notes=NOTES) -> Path:
    """A repository with just what publish_release reads."""
    addon = base / "addon" / "AzerothKart"
    addon.mkdir(parents=True)
    (addon / "Core.lua").write_text(f'local _, AK = ...\nAK.version = "{version}"\n', "utf-8")
    for index, name in enumerate(("AzerothKart.toc", "AzerothKart_Camelot.toc")):
        lines = [f"## Interface: {interface}", "## Title: Azeroth Kart",
                 f"## Version: {(toc_versions or [version, version])[index]}"]
        if project:
            lines.append(f"## X-Curse-Project-ID: {project}")
        (addon / name).write_text("\n".join(lines + ["", "Core.lua", ""]), "utf-8")
    (base / "docs" / "release").mkdir(parents=True)
    (base / "docs" / "release" / "CHANGELOG.md").write_text(notes, "utf-8")
    release = base / "release"
    release.mkdir()
    (release / f"AzerothKart-{version}.zip").write_bytes(b"PK\x03\x04" + bytes(range(256)) * 64 + b"\r\n--x--\r\n")
    return base


class StandIn(BaseHTTPRequestHandler):
    """CurseForge's two endpoints, as far as the script uses them."""
    def log_message(self, *args):
        pass

    def answer(self, status, payload):
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        self.server.seen.append(("GET", self.path, dict(self.headers), b""))
        if self.server.fail:
            return self.answer(*self.server.fail)
        if self.path == "/api/game/versions":
            return self.answer(200, self.server.versions)
        self.answer(404, {"errorMessage": "not here"})

    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        self.server.seen.append(("POST", self.path, dict(self.headers), body))
        if self.server.fail:
            return self.answer(*self.server.fail)
        if re.fullmatch(r"/api/projects/\d+/upload-file", self.path):
            return self.answer(200, {"id": 4242})
        self.answer(404, {"errorMessage": "not here"})


def parts(content_type: str, body: bytes) -> dict:
    """A multipart body's parts by name: (filename, content type, bytes)."""
    boundary = re.search(r"boundary=(\S+)", content_type).group(1).encode()
    found = {}
    for chunk in body.split(b"--" + boundary)[1:]:
        if chunk.startswith(b"--"):
            break
        head, _, data = chunk[2:].partition(b"\r\n\r\n")
        head = head.decode()
        name = re.search(r'name="([^"]+)"', head).group(1)
        filename = re.search(r'filename="([^"]+)"', head)
        kind = re.search(r"Content-Type: (\S+)", head)
        found[name] = (filename.group(1) if filename else None, kind.group(1) if kind else None, data[:-2])
    return found


class Server:
    def __enter__(self):
        self.httpd = ThreadingHTTPServer(("127.0.0.1", 0), StandIn)
        self.httpd.seen, self.httpd.versions, self.httpd.fail = [], list(VERSIONS), None
        threading.Thread(target=self.httpd.serve_forever, daemon=True).start()
        self.httpd.url = f"http://127.0.0.1:{self.httpd.server_address[1]}"
        return self.httpd

    def __exit__(self, *exc):
        self.httpd.shutdown()
        self.httpd.server_close()


def run(argv, env):
    """main() with the given environment; its exit code (or message) and output."""
    out, err = io.StringIO(), io.StringIO()
    with mock.patch.dict(os.environ, env, clear=True), contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        try:
            code = publish.main(argv)
        except SystemExit as stop:
            code = stop.code
    return code, out.getvalue(), err.getvalue()


class Checks(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.base = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def test_interface_numbers_become_curseforge_names(self):
        tree(self.base, interface="16001")
        self.assertEqual(publish.game_version_names(self.base), ["1.60.1"])
        (self.base / "addon" / "AzerothKart" / "AzerothKart.toc").write_text("## Interface: 11508, 16001, 120007\n", "utf-8")
        self.assertEqual(publish.game_version_names(self.base), ["1.15.8", "1.60.1", "12.0.7"])
        (self.base / "addon" / "AzerothKart" / "AzerothKart.toc").write_text("## Interface: forever\n", "utf-8")
        with self.assertRaises(SystemExit):
            publish.game_version_names(self.base)

    def test_the_tag_core_lua_tocs_and_notes_must_agree(self):
        tree(self.base)
        self.assertEqual(publish.check(self.base, "v1.0.1"), "1.0.1")
        with self.assertRaisesRegex(SystemExit, "does not match"):
            publish.check(self.base, "v1.0.2")
        with self.assertRaisesRegex(SystemExit, "does not match"):
            publish.check(self.base, "1.0.1")

    def test_a_toc_with_another_version_is_refused(self):
        tree(self.base, toc_versions=["1.0.1", "1.0.0"])
        with self.assertRaisesRegex(SystemExit, "AzerothKart_Camelot.toc"):
            publish.check(self.base, "v1.0.1")

    def test_notes_are_the_versions_section_only(self):
        tree(self.base)
        self.assertEqual(publish.notes(self.base, "1.0.1"), "- A fix.\n- Another.\n")
        self.assertEqual(publish.notes(self.base, "1.0.0"), "The first public release.\n")
        with self.assertRaisesRegex(SystemExit, "no section '## 1.0.2'"):
            publish.notes(self.base, "1.0.2")
        with self.assertRaisesRegex(SystemExit, "no section '## 1.0'"):
            publish.notes(self.base, "1.0")

    def test_a_version_without_notes_cannot_be_released(self):
        tree(self.base, notes="# Notes\n\n## 1.0.1\n\n## 1.0.0\n\nFirst.\n")
        with self.assertRaisesRegex(SystemExit, "is empty"):
            publish.check(self.base, "v1.0.1")
        changelog = self.base / "docs" / "release" / "CHANGELOG.md"
        changelog.write_text("# Notes\n\n## 1.0.0\n\nFirst.\n", "utf-8")
        with self.assertRaisesRegex(SystemExit, "no section"):
            publish.check(self.base, "v1.0.1")

    def test_github_notes_end_with_the_install_steps(self):
        tree(self.base)
        code, out, _ = run(["--root", str(self.base), "notes", "1.0.1", "--github"], {})
        self.assertEqual(code, 0)
        self.assertTrue(out.startswith("- A fix.\n- Another.\n"))
        self.assertIn("Download `AzerothKart-1.0.1.zip` below.", out)
        self.assertIn("fan-made addon", out)

    def test_check_prints_the_version_for_the_workflow(self):
        tree(self.base)
        self.assertEqual(run(["--root", str(self.base), "check", "v1.0.1"], {})[:2], (0, "version=1.0.1\n"))

    def test_game_versions_are_picked_by_name_and_never_guessed(self):
        self.assertEqual(publish.pick_game_versions(VERSIONS, ["1.60.1"]), [14444])
        twice = VERSIONS + [{"id": 15555, "gameVersionTypeID": 517, "name": "1.60.1"}]
        self.assertEqual(publish.pick_game_versions(twice, ["1.60.1"]), [14444])
        elsewhere = [{"id": 16666, "gameVersionTypeID": 99, "name": "1.60.1"}]
        self.assertEqual(publish.pick_game_versions(elsewhere, ["1.60.1"]), [16666])
        for listed in ([], VERSIONS[:2], elsewhere * 2, [{"id": "x", "gameVersionTypeID": publish.FOREVER_TYPE, "name": "1.60.1"}]):
            with self.assertRaises(SystemExit):
                publish.pick_game_versions(listed, ["1.60.1"])
        with self.assertRaises(SystemExit):
            publish.pick_game_versions({"error": "nope"}, ["1.60.1"])


class Upload(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.base = tree(Path(self.tmp.name))
        self.archive = self.base / "release" / "AzerothKart-1.0.1.zip"

    def tearDown(self):
        self.tmp.cleanup()

    def argv(self, url, *more):
        return ["--root", str(self.base), "curseforge", str(self.archive), "--api", url, *more]

    def test_the_upload_sends_the_package_with_its_notes_and_game_version(self):
        summary = self.base / "summary.md"
        with Server() as server:
            code, out, err = run(self.argv(server.url), {"CF_API_KEY": TOKEN, "GITHUB_STEP_SUMMARY": str(summary)})
        self.assertEqual(code, 0, err)
        self.assertEqual([(method, path) for method, path, _, _ in server.seen],
                         [("GET", "/api/game/versions"), ("POST", "/api/projects/1234567/upload-file")])
        for _, _, headers, _ in server.seen:
            self.assertEqual({k.lower(): v for k, v in headers.items()}["x-api-token"], TOKEN)
        _, _, headers, body = server.seen[1]
        sent = parts({k.lower(): v for k, v in headers.items()}["content-type"], body)
        self.assertEqual(set(sent), {"metadata", "file"})
        self.assertEqual(sent["file"][:2], ("AzerothKart-1.0.1.zip", "application/zip"))
        self.assertEqual(sent["file"][2], self.archive.read_bytes())
        metadata = json.loads(sent["metadata"][2])
        self.assertEqual(metadata, {"changelog": "- A fix.\n- Another.\n", "changelogType": "markdown",
                                    "displayName": "Azeroth Kart 1.0.1", "releaseType": "release",
                                    "gameVersions": [14444]})
        self.assertIn("as file 4242", out)
        self.assertIn("as file 4242", summary.read_text("utf-8"))
        self.assertNotIn(TOKEN, out + err)

    def test_the_environment_names_the_project_before_the_toc(self):
        with Server() as server:
            code, _, err = run(self.argv(server.url), {"CF_API_KEY": TOKEN, "CURSEFORGE_PROJECT_ID": "7654321"})
        self.assertEqual(code, 0, err)
        self.assertEqual(server.seen[1][1], "/api/projects/7654321/upload-file")

    def test_a_refusal_is_reported_without_the_token(self):
        with Server() as server:
            server.fail = (403, {"errorCode": 1009, "errorMessage": f"Token {TOKEN} is not valid"})
            code, out, err = run(self.argv(server.url), {"CF_API_KEY": TOKEN})
        self.assertIn("403", str(code))
        self.assertIn("<token>", str(code))
        self.assertNotIn(TOKEN, str(code) + out + err)

    def test_an_unreachable_server_is_reported(self):
        with Server() as server:
            url = server.url
        code, _, _ = run(self.argv(url), {"CF_API_KEY": TOKEN})
        self.assertIn("could not be reached", str(code))

    def test_no_token_or_no_project_stops_before_any_request(self):
        with Server() as server:
            code, _, _ = run(self.argv(server.url), {})
            self.assertIn("CF_API_KEY is not set", str(code))
            for name in ("AzerothKart.toc", "AzerothKart_Camelot.toc"):
                (self.base / "addon" / "AzerothKart" / name).write_text("## Interface: 16001\n## Version: 1.0.1\n", "utf-8")
            code, _, _ = run(self.argv(server.url), {"CF_API_KEY": TOKEN})
            self.assertIn("No CurseForge project number", str(code))
        self.assertEqual(server.seen, [])

    def test_a_dry_run_uploads_nothing(self):
        with Server() as server:
            code, out, err = run(self.argv(server.url, "--dry-run"), {})
            self.assertEqual(code, 0, err)
            self.assertIn("not looked up: no token", out)
            self.assertEqual(server.seen, [])
            code, out, err = run(self.argv(server.url, "--dry-run"), {"CF_API_KEY": TOKEN})
            self.assertEqual(code, 0, err)
            self.assertIn('"gameVersions": [\n  14444\n ]', out)
        self.assertEqual([method for method, *_ in server.seen], ["GET"])
        self.assertNotIn(TOKEN, out)

    def test_the_setup_check_proves_the_token_and_uploads_nothing(self):
        summary = self.base / "summary.md"
        with Server() as server:
            argv = ["--root", str(self.base), "curseforge-check", "--api", server.url]
            code, out, err = run(argv, {"CF_API_KEY": TOKEN, "GITHUB_STEP_SUMMARY": str(summary)})
            self.assertEqual(code, 0, err)
            self.assertIn("the project is 1234567", out)
            self.assertIn("1.60.1 (id 14444)", out)
            self.assertIn("Nothing was uploaded", summary.read_text("utf-8"))
            self.assertEqual([method for method, *_ in server.seen], ["GET"])
            server.fail = (401, {"errorMessage": f"bad token {TOKEN}"})
            code, out, err = run(argv, {"CF_API_KEY": TOKEN})
            self.assertIn("401", str(code))
            self.assertNotIn(TOKEN, str(code) + out + err)
            server.fail = None
            code, _, _ = run(argv, {})
            self.assertIn("CF_API_KEY is not set", str(code))
        self.assertEqual([method for method, *_ in server.seen], ["GET", "GET"])

    def test_the_tocs_must_name_the_same_project(self):
        camelot = self.base / "addon" / "AzerothKart" / "AzerothKart_Camelot.toc"
        camelot.write_text(camelot.read_text("utf-8").replace("1234567", "7654321"), "utf-8")
        with Server() as server:
            code, _, _ = run(["--root", str(self.base), "curseforge-check", "--api", server.url], {"CF_API_KEY": TOKEN})
            self.assertIn("different CurseForge projects", str(code))
            code, _, err = run(["--root", str(self.base), "curseforge-check", "--api", server.url],
                               {"CF_API_KEY": TOKEN, "CURSEFORGE_PROJECT_ID": "1234567"})
            self.assertEqual(code, 0, err)

    def test_only_this_versions_package_is_uploaded(self):
        other = self.base / "release" / "AzerothKart-1.0.0.zip"
        other.write_bytes(b"PK")
        with Server() as server:
            code, _, _ = run(["--root", str(self.base), "curseforge", str(other), "--api", server.url], {"CF_API_KEY": TOKEN})
        self.assertIn("is not the package of version 1.0.1", str(code))
        self.assertEqual(server.seen, [])


class ThisRepository(unittest.TestCase):
    def test_the_current_version_can_be_released(self):
        number = publish.version(ROOT)
        self.assertEqual(publish.check(ROOT, f"v{number}"), number)
        self.assertEqual(publish.game_version_names(ROOT), ["1.60.1", "1.60.2"])

    def test_both_tocs_name_the_curseforge_project(self):
        with mock.patch.dict(os.environ, {}, clear=True):
            self.assertEqual(publish.project_number(ROOT), "1890117")

    def test_the_workflow_runs_these_steps(self):
        workflow = (ROOT / ".github" / "workflows" / "release.yml").read_text("utf-8")
        for step in ("scripts/publish_release.py check", "scripts/build_release.py",
                     "scripts/publish_release.py notes", "scripts/publish_release.py curseforge",
                     "scripts/publish_release.py curseforge-check", "workflow_dispatch",
                     "github.event_name == 'push' && github.ref_type == 'tag'",
                     "secrets.CF_API_KEY", "tags:"):
            self.assertIn(step, workflow)

    def test_curseforge_is_checked_before_anything_is_published(self):
        workflow = (ROOT / ".github" / "workflows" / "release.yml").read_text("utf-8")
        job = workflow[workflow.index("\n  release:\n"):]
        order = [job.index(step) for step in (
            "publish_release.py check ", "publish_release.py curseforge-check", "scripts/build_release.py",
            "gh release upload", "gh release create", 'publish_release.py curseforge "release/')]
        self.assertEqual(order, sorted(order))


if __name__ == "__main__":
    unittest.main()
