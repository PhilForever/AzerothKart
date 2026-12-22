#!/usr/bin/env python3
"""Build the addon's release package: release/AzerothKart-<version>.zip and the
folder it was made from, with a manifest of every file's SHA-256.

    python scripts/build_release.py                      # compressed track pictures
    python scripts/build_release.py --pictures original  # every picture as in the source
    python scripts/build_release.py --budget 150         # stop encoding after 150 s; run again to go on

The source tree keeps every picture as an uncompressed TGA. The package
turns the big track pictures (seven tenths of the size) into the client's own
BLP format with DXT1 colour, eight times smaller, and points Courses.lua at
them; everything else is copied byte for byte.
DXT1 is lossy, so the policy is narrow and checked:

- only `Assets/Tracks/<track>/Background*.tga`, and only when fully opaque
  with power-of-two sides: drawn large and busy, where the loss does not
  show. Karts, menus, effects and previews stay as they are;
- `KEEP_ORIGINAL` names track pictures that stay uncompressed because the
  loss did show there (flat ground with small bright props);
- each BLP is decoded again and compared with its source, by this script's
  own decoder and, when Pillow is installed, by Pillow's.

Nothing here publishes, installs or runs the game. Needs numpy.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
import time
import zipfile
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import blp  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / "addon" / "AzerothKart"
NAME = "AzerothKart"
ENCODER = "bc1-v1-p4"              # part of the cache key: change it with the encoder
PASSES = 4
MIN_PSNR = 30.0                    # a picture decoding worse than this fails the build
# Track pictures that stay uncompressed, and why.
KEEP_ORIGINAL = {
    "Assets/Tracks/SaltFlats/Background.tga":
        "Mirage Raceway: flat sand with small bright props; DXT1 visibly dulls the barrels, flags and hazard stripes",
}
PICTURE = re.compile(r"^Assets/Tracks/[^/]+/Background\d*\.tga$")


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def version() -> str:
    core = (ADDON / "Core.lua").read_text("utf-8")
    found = re.search(r'^AK\.version = "(\d+\.\d+\.\d+)"$', core, re.M)
    if not found:
        raise SystemExit("Core.lua: AK.version not found")
    for toc in sorted(ADDON.glob("*.toc")):
        if f"## Version: {found.group(1)}" not in toc.read_text("utf-8").splitlines():
            raise SystemExit(f"{toc.name}: version differs from Core.lua's {found.group(1)}")
    return found.group(1)


def commit() -> str | None:
    try:
        done = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, capture_output=True, text=True, timeout=20)
        dirty = subprocess.run(["git", "status", "--porcelain", "--", "addon/AzerothKart"], cwd=ROOT,
                               capture_output=True, text=True, timeout=60)
    except (OSError, subprocess.SubprocessError):
        return None
    if done.returncode != 0:
        return None
    return done.stdout.strip() + ("+changes" if dirty.stdout.strip() else "")


def lua_name(relative: str) -> str:
    """A picture's last two path parts as Courses.lua writes them: Stormwind\\\\Background.tga."""
    folder, file = relative.split("/")[-2:]
    return f"{folder}\\\\{file}"


def follows_first(relative: str, converted: list[str], text: str) -> bool:
    """A zone run's picture past its first: Courses.lua names Background1 alone
    and takes the others' names, ending and all, from it (zoneScenery), so they
    are converted with it or not at all."""
    found = re.match(r"^(.*/([^/]+)/Background)([2-9]|[1-9]\d+)\.tga$", relative)
    if not found or found.group(1) + "1.tga" not in converted:
        return False
    first = re.escape(lua_name(found.group(1) + "1.tga"))
    return re.search(r'source="Zones"[^{}]*background=TRACKS \.\. "' + first, text) is not None


def rewrite_courses(text: str, converted: list[str]) -> tuple[str, dict[str, int]]:
    """Courses.lua with each converted picture's name ending in .blp. Returns the
    text and how often each name was replaced; a picture named nowhere, and not
    named after its course's first (follows_first), is an error."""
    counts, source = {}, text
    for relative in converted:
        old = lua_name(relative)
        new = old[:-4] + ".blp"
        counts[relative] = text.count(old)
        if counts[relative] == 0 and not follows_first(relative, converted, source):
            raise SystemExit(f"Courses.lua does not name {old}; the package would ship a picture nothing loads")
        text = text.replace(old, new)
    return text, counts


def referenced(lua_texts: dict[str, str]) -> set[str]:
    """Every picture file name (its last path part) the Lua sources mention."""
    names = set()
    for text in lua_texts.values():
        for found in re.finditer(r"([A-Za-z0-9_]+\.(?:tga|blp))", text):
            names.add(found.group(1))
    return names


def encode_picture(source: Path, cache: Path) -> tuple[bytes, dict]:
    """A track picture's DXT1 blocks (from the cache when its source and the
    encoder are unchanged), verified against the source."""
    raw = source.read_bytes()
    rgba = blp.read_tga(source)
    if not (rgba[..., 3] == 255).all():
        raise SystemExit(f"{source}: not fully opaque; DXT1 without transparency would change it")
    rgb = np.ascontiguousarray(rgba[..., :3])
    height, width = rgb.shape[:2]
    cached = cache / f"{sha256(raw)}-{ENCODER}.dxt1"
    started = time.time()
    if cached.is_file():
        blocks, fresh = cached.read_bytes(), False
    else:
        blocks, fresh = blp.encode_bc1(rgb, PASSES), True
        cache.mkdir(parents=True, exist_ok=True)
        cached.write_bytes(blocks)
    decoded = blp.decode_bc1(blocks, width, height)
    quality = blp.psnr(rgb, decoded)
    if quality < MIN_PSNR:
        raise SystemExit(f"{source}: decodes at {quality:.2f} dB, under the {MIN_PSNR} dB floor")
    if blp.uses_three_colour_form(blocks):
        raise SystemExit(f"{source}: a block uses DXT1's transparent index")
    return blocks, {"width": width, "height": height, "psnr": round(quality, 2), "source_sha256": sha256(raw),
                    "source_bytes": len(raw), "encoded_now": fresh, "seconds": round(time.time() - started, 1)}


def check_with_pillow(path: Path) -> str:
    """Read the written BLP with Pillow (an independent reader) and compare
    with this script's decoding. Pillow widens the 5-6-5 bit colours by
    shifting alone, where the client and `blp.decode_bc1` also repeat the
    high bits, so its channels may read up to 8, 4 and 8 lower: anything
    beyond that means the two read the file differently."""
    try:
        from PIL import Image
    except ImportError:
        return "not checked (Pillow is not installed)"
    with Image.open(path) as image:
        if image.format != "BLP" or image.mode != "RGB":
            raise SystemExit(f"{path}: Pillow reads it as {image.format} {image.mode}, expected an opaque BLP")
        theirs = np.asarray(image).astype(np.int16)
    info = blp.read_blp2(path)
    ours = blp.decode_bc1(info["data"], info["width"], info["height"]).astype(np.int16)
    if theirs.shape != ours.shape:
        raise SystemExit(f"{path}: Pillow reads {theirs.shape}, expected {ours.shape}")
    apart = np.abs(theirs - ours).reshape(-1, 3).max(axis=0)
    if (apart > np.array([8, 4, 8])).any():
        raise SystemExit(f"{path}: Pillow decodes it differently (channels apart by {apart.tolist()})")
    return "read the same"


def build(pictures: str, out: Path, cache: Path, budget: float | None) -> int:
    started = time.time()
    number = version()
    files = sorted(str(path.relative_to(ADDON)).replace("\\", "/") for path in ADDON.rglob("*") if path.is_file())
    convert = [name for name in files if PICTURE.match(name) and name not in KEEP_ORIGINAL] if pictures == "compressed" else []
    for name in KEEP_ORIGINAL:
        if name not in files:
            raise SystemExit(f"KEEP_ORIGINAL names {name}, which the addon does not have")

    # Encode first (the slow part), so that a run cut short has changed nothing.
    encoded, report = {}, {}
    for name in convert:
        raw = (ADDON / name).read_bytes()
        waiting = not (cache / f"{sha256(raw)}-{ENCODER}.dxt1").is_file()
        if waiting and budget is not None and time.time() - started > budget:
            left = [n for n in convert if n not in encoded]
            print(f"Stopped at the time budget with {len(left)} picture(s) still to encode; run again to continue.")
            return 3
        encoded[name], report[name] = encode_picture(ADDON / name, cache)
        print(f"  {name}: {report[name]['width']}x{report[name]['height']}, {report[name]['psnr']:.2f} dB"
              f"{'' if report[name]['encoded_now'] else ' (cached)'}", flush=True)

    suffix = "" if pictures == "compressed" else "-uncompressed"
    stem = f"{NAME}-{number}{suffix}"
    folder = out / stem / NAME
    if folder.parent.exists():
        shutil.rmtree(folder.parent)
    folder.mkdir(parents=True)

    lua_source = {name: (ADDON / name).read_text("utf-8") for name in files if name.endswith(".lua")}
    courses, replaced = rewrite_courses(lua_source["Courses.lua"], convert)
    lua_packaged = dict(lua_source, **{"Courses.lua": courses})

    manifest = {}
    for name in files:
        target = folder / name
        target.parent.mkdir(parents=True, exist_ok=True)
        if name in encoded:
            target = target.with_suffix(".blp")
            blp.write_blp2_dxt1(target, report[name]["width"], report[name]["height"], encoded[name])
            report[name]["pillow"] = check_with_pillow(target)
            report[name]["courses_lua_replacements"] = replaced[name]
        elif name == "Courses.lua":
            target.write_bytes(courses.encode("utf-8"))
        else:
            shutil.copyfile(ADDON / name, target)
        relative = str(target.relative_to(folder)).replace("\\", "/")
        manifest[relative] = {"sha256": sha256(target.read_bytes()), "bytes": target.stat().st_size}
        if name not in encoded and name != "Courses.lua" and manifest[relative]["sha256"] != sha256((ADDON / name).read_bytes()):
            raise SystemExit(f"{name}: the copy differs from its source")

    # Every picture the Lua names is in the package, and every packaged picture is named.
    names = referenced(lua_packaged)
    grounds = [name for name in files if PICTURE.match(name)]
    names |= {Path(name).with_suffix(".blp" if name in encoded else ".tga").name for name in grounds
              if follows_first(name, grounds, lua_source["Courses.lua"])}
    shipped = {Path(name).name for name in manifest if name.endswith((".tga", ".blp"))}
    if names - shipped:
        raise SystemExit(f"Lua names pictures the package lacks: {sorted(names - shipped)}")
    if shipped - names:
        raise SystemExit(f"The package holds pictures no Lua names: {sorted(shipped - names)}")
    # Courses.lua differs from its source in the converted names only.
    undone = courses
    for name in convert:
        undone = undone.replace(lua_name(name)[:-4] + ".blp", lua_name(name))
    if undone != lua_source["Courses.lua"]:
        raise SystemExit("Courses.lua changed in more than the converted pictures' names")

    archive = out / f"{stem}.zip"
    with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as bundle:
        for relative in sorted(manifest):
            entry = zipfile.ZipInfo(f"{NAME}/{relative}", date_time=(2026, 12, 20, 0, 0, 0))
            entry.compress_type = zipfile.ZIP_DEFLATED
            entry.external_attr = 0o644 << 16
            bundle.writestr(entry, (folder / relative).read_bytes(), compresslevel=9)
    with zipfile.ZipFile(archive) as bundle:
        listed = bundle.namelist()
        if listed != [f"{NAME}/{relative}" for relative in sorted(manifest)]:
            raise SystemExit("the ZIP's entries differ from the manifest")
        for relative, entry in manifest.items():
            if sha256(bundle.read(f"{NAME}/{relative}")) != entry["sha256"]:
                raise SystemExit(f"{relative}: the ZIP's copy differs")

    installed = sum(entry["bytes"] for entry in manifest.values())
    source_bytes = sum((ADDON / name).stat().st_size for name in files)
    record = {"name": NAME, "version": number, "pictures": pictures, "commit": commit(), "encoder": ENCODER if convert else None,
              "files": len(manifest), "installed_bytes": installed, "source_bytes": source_bytes,
              "zip": archive.name, "zip_bytes": archive.stat().st_size, "zip_sha256": sha256(archive.read_bytes()),
              "kept_original": KEEP_ORIGINAL if pictures == "compressed" else {},
              "converted": report, "manifest": manifest}
    (out / f"{stem}.json").write_text(json.dumps(record, indent=1) + "\n", "utf-8")
    print(f"{archive.name}: {len(manifest)} files, {installed / 1e6:.1f} MB installed "
          f"(source {source_bytes / 1e6:.1f} MB), ZIP {archive.stat().st_size / 1e6:.1f} MB, "
          f"{len(convert)} picture(s) as BLP; commit {record['commit']}")
    print(f"Built in {out} (NOT tested in the game, NOT published). Record: {stem}.json")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--pictures", choices=("compressed", "original"), default="compressed")
    parser.add_argument("--out", default=str(ROOT / "release"), help="where the folder, ZIP and record go (default release/)")
    parser.add_argument("--cache", default=str(ROOT / "local-artifacts" / "blp-cache"),
                        help="encoded pictures kept between runs (default local-artifacts/blp-cache/)")
    parser.add_argument("--budget", type=float, help="seconds after which no new picture is started; exit code 3 then")
    args = parser.parse_args()
    return build(args.pictures, Path(args.out), Path(args.cache), args.budget)


if __name__ == "__main__":
    sys.exit(main())
