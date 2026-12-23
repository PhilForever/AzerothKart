# Packaging, deployment and release policy

## Release 1.2.1 (prepared 2026-12-23)

Two things the owner asked for the night 1.2.0 came out: [Everlook as it is](art/tracks/winterspring.md#what-the-owner-asked), and an answer to why the one other player with the addon was "getting a lot of "No player named '...' is currently playing"" ([the cause and what is changed](AUTOMATIC_SCORES.md#when-a-partner-logs-off)). It is published as 1.2.0 was, by [one push](#release-120-prepared-2026-12-22), from the repository's folder:

```
git push --atomic origin <commit>:refs/heads/main <commit>:refs/tags/v1.2.1
```

- **What is in it:** [the players' notes](release/CHANGELOG.md): the chat no longer fills with those lines, and Everlook is the walled town at the right of Winterspring's start.
- **Who needs it for what:** the chat lines come up at the client that whispers, so it is **the other player** who has to update to be rid of them; the owner's own version changes nothing for him. The two versions exchange scores and race each other on every track, Winterspring included.
- **Version and interface:** `## Version: 1.2.1` in both TOCs and `AK.version`; `## Interface: 16001, 16002` as before. (His live client is now build 71619 of 1.60.1; its interface number is the same.)
- **Texts:** nothing that `README.md` or [the page text](release/DESCRIPTION.md) says changes. The page on CurseForge still counts what it counted; its text is changed there by hand.
- **Not run in the client: anything of it.** He looked at Everlook's picture and wrote "Image looks good, approved."; how the town looks in the game, and that the chat stays quiet there, is [still to be seen](../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-check-of-the-chat-after-a-friend-logs-off-121-proposed).
- **Checked:** [the test plan](TEST_PLAN.md#release-121-claudefront-page-2026-12-23).
- **Package,** built from `02b4479` on his computer: 212 files, 194.9 MB installed, ZIP 69.9 MB (69,863,973 bytes, SHA-256 `02ee111b…`). Against 1.2.0's, 29 files differ: Winterspring's pictures and data, the thumbnails, the three score modules, and the number in three. The same build elsewhere has the same 212 files, byte for byte, in a ZIP half a megabyte smaller (another zlib). It lies in Claude's worktree (`release/AzerothKart-1.2.1.zip`) for an install at his word.
- **Preparing it published and pushed nothing.**

## Release 1.2.0 (prepared 2026-12-22)

The owner, the same evening, given Winterspring and a push that publishes nothing: "Isn't it possible to push to github and publish to curseforge at the same time ish?" It is: **one push carries `main` and the version's tag together.** GitHub has the code and the tag at once; the tag starts the release job, which makes the GitHub release and the CurseForge upload about half an hour later, and CurseForge then approves the file (1.1.0's took fourteen minutes). From the repository's folder:

```
git push --atomic origin <commit>:refs/heads/main <commit>:refs/tags/v1.2.0
```

- **`--atomic`: both or neither.** A refused `main` then cannot leave behind a tag that publishes a commit `main` does not hold. A server that cannot do it refuses the push.
- **The commit is named, not the branch,** so that work done on the branch later is not published by a push made late.
- **Tried on a throwaway copy of the repository** at the state GitHub was in (`main` and `v1.1.0` at `6553c1f`; he has since pushed Winterspring, `11eff63`, which publishes nothing, and the same push brings `main` on from there): both land in one push; with `main` moved on by someone else, neither does. On GitHub the two are two events, each with its own run: the setup check for `main` and the release job for the tag ([path filters are not evaluated for tags](https://docs.github.com/en/actions/writing-workflows/choosing-when-your-workflow-runs/triggering-a-workflow)).
- **What is in it:** [the players' notes](release/CHANGELOG.md): [Winterspring](art/tracks/winterspring.md), first in the Road to Hyjal, and the trees of the cup's other two overlapping the right way round.
- **Version and interface:** `## Version: 1.2.0` in both TOCs and `AK.version`; `## Interface: 16001, 16002` as in 1.1.0.
- **The players' notes go out by themselves:** the job sends the version's part of [release/CHANGELOG.md](release/CHANGELOG.md) with the upload and makes it the GitHub release's text. Seen on both sites for 1.1.0 on 2026-12-22: "What's new" on the file's page on CurseForge, and the release on GitHub. (He had asked: "What about some kind of release notes or changelog?") The front page links them now.
- **Texts:** `README.md` and [the page text](release/DESCRIPTION.md) count seventeen tracks in five cups. The page on CurseForge keeps its text until it is changed there by hand.
- **Not run in the client: nothing of Winterspring** ([its check](../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-winterspring-check-proposed)), and the new drawing order of the trees on Felwood and Mount Hyjal neither. He is told so with the command; whether he drives it first is his to choose.
- **Checked:** the job's steps that need no CurseForge, on this version: the tag check (`v1.2.0` taken, `v1.1.0` refused), the validator, the Python tests, the Lua 5.1 suite, the notes and the package. The whole job was not rehearsed again: its file and its script are the ones 1.1.0 was published with, and it has 45 minutes for what took 1.1.0 twenty-seven and should take this thirty.
- **Package,** built from `9b45439`: 212 files, 194.9 MB installed, ZIP 69.4 MB (69,363,162 bytes, SHA-256 `45098a7f…`). Against the build Winterspring was checked on, three files differ: both TOCs and `Core.lua`, by the number. It lies in Claude's worktree on his computer (`release/AzerothKart-1.2.0.zip`) for an install at his word.
- **Preparing it published and pushed nothing.**
- **Published (2026-12-22):** he ran that one command the same evening, at `7b09834`. `main` and the tag landed together; the GitHub release "Azeroth Kart 1.2.0" was made at 22:58, and CurseForge lists the file first, 66.6 MB by its own count, for 1.60.1 and 1.60.2, with these notes (read 2026-12-23, 00:38). One push for both sites works.
- **Run in the client since:** the owner drove Winterspring to its finish at 00:03 that night ([what is known of it](evidence/2026-12-23-release-1.2.0-in-the-client.md)) and had Everlook rebuilt: 1.2.1, above.

## Release 1.1.0 (prepared 2026-12-22)

The owner, 2026-12-22: "I've pushed the past updates to git but I dont see them on curseforge, check pls". What was found the same evening:

- **A push to `main` publishes nothing; a version tag does** ([below](#publishing-a-version)). The three runs on the repository's Actions page, one for each of his pushes of 2026-12-21, were the setup check alone. The last, on `fbb6ae8`: "the token works, the project is 1890117, and a release of this TOC is tagged with game version 1.60.1 (id 17053). Nothing was uploaded." The only tag was `v1.0.0`, made before the workflow existed.
- **The CurseForge project is approved and public,** with one file: `AzerothKart-1.0.0.zip`, uploaded by him by hand on 2026-12-20 and tagged 1.60.1 and 1.60.2.
- **The two zone maps were not on GitHub yet:** its `main` was `fbb6ae8`, the AddOn list's icon.

This version made the work since 1.0.0 one that could be tagged. Preparing it published nothing; his tag did.

- **What is in it:** [the players' notes](release/CHANGELOG.md): the minimap button, the AddOn list's icon, and a fifth cup, Road to Hyjal, with Felwood and Mount Hyjal.
- **Version and interface:** `## Version: 1.1.0` in both TOCs and `AK.version`; `## Interface: 16001, 16002`, the live client's (1.60.1) and the test realm's (1.60.2; another addon in the owner's folder lists the same number). The upload is then tagged for both, as his first one is. Nothing was run on 1.60.2.
- **Run in the client:** the owner looked at both maps on 2026-12-22 and wrote "Maps look good, lets go." ([what that does and does not show](evidence/2026-12-22-release-1.1.0-in-the-client.md)). Point by point, three checks are still open in [the manual checklist](../tests/MANUAL_CLIENT_CHECKLIST.md): [the minimap button](../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-minimap-button-check-proposed), [Felwood](../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-felwood-check-proposed) and [Mount Hyjal](../tests/MANUAL_CLIENT_CHECKLIST.md#deferred-mount-hyjal-check-proposed).
- **Rehearsed:** the job's own steps, in order, in a fresh clone with the runner's Python 3.12 and pinned tools, against a stand-in CurseForge that lists 1.60.1 and 1.60.2 and a stand-in `gh`: every step passed in 22 minutes (the checks 2 min 38 s, the build without any kept picture 19 min 37 s; the job may take 45). Its ZIP is the installed one byte for byte (SHA-256 `fcd714c1…`), and what reached the stand-in was that file, tagged for both game versions, with the 1.1.0 notes.
- **In the owner's live client since 2026-12-22** at his word ("sweet, get the newest maps into my addons folder so i can test"): the package built from `6553c1f` (189 files, 176.6 MB, ZIP 60.2 MB, SHA-256 `fcd714c1…`) was copied over the 1.0.0 files in his live client's addon folder: 15 files changed, 79 new, none deleted, all 189 then read back and equal to the package's record. The 110 files that were there are kept beside the install record, `local-artifacts/installs/20261222-172030/` in Claude's worktree.
- **On GitHub:** he pushed `6553c1f` to `main` at 18:29 the same evening. The setup check on it (run 4) passed against CurseForge itself: "a release of this TOC is tagged with game version 1.60.1 (id 17053), 1.60.2 (id 17629). Nothing was uploaded."
- **Published (2026-12-22):** he pushed the tag `v1.1.0` at `6553c1f` the same evening. The release job's first real run (run 5) passed in 26 min 53 s: the GitHub release "Azeroth Kart 1.1.0" was made at 19:13, and the job's summary says "Uploaded AzerothKart-1.1.0.zip to CurseForge project 1890117 as file 10531337, game version 1.60.1, 1.60.2, release." CurseForge approved the file at 19:27 and lists it first, tagged for both versions (read off its own file list the same evening). Its ZIP is 60,570,743 bytes, 0.4 MB more than the rehearsed one that is in his client (60,166,908): the runner encodes and compresses the pictures itself. The two were not compared file by file.
- **How it was published:** from the repository's folder, one command that makes the tag on GitHub at the commit he tested, which starts the job:

  ```
  git push origin 6553c1f:refs/tags/v1.1.0
  ```

  Tried on a throwaway copy of the repository. (`main` had been pushed before it; since 1.2.0 both go in one push.)
- **The addon's page on CurseForge keeps its text:** an upload brings the file and its notes only. [The new page text](release/DESCRIPTION.md) (sixteen tracks in five cups) is put on the page by hand; as far as is known here it is not there yet.
- **After it:** Winterspring and the canopy's drawing order, in 1.2.0 above.

## Release 1.0.0 (the owner's decision, 2026-12-20)

The owner, 2026-12-19: "I want to publish." Asked the next day what only he could settle, he answered: **"Name: Azeroth Kart. Multiplayer is no longer experimental. No beta."**; on the art's redistribution status ([ASSET_SOURCES](art/ASSET_SOURCES.md), [ADR 0009](adr/0009-warcraft-iii-asset-reuse.md)): **"No need to judge the legal side. Leave it alone."**; the pictures to be compressed "as long as no visible quality is lost"; a description, a changelog and a player readme to be written, with screenshots from him; and "Gonna be on GitHub and Curseforge."

This is his authorization to prepare and publish version 1.0.0. It replaces the release target below as the working plan; **the checklist below is left as it was written and none of its boxes is ticked by this**. What has and has not been checked is stated here and in the handoffs, not implied by the version number.

- **Name and version:** `## Title: Azeroth Kart`, `## Version: 1.0.0` in both TOCs, `AK.version = "1.0.0"` (the validator keeps the three equal). The home screen says "Multiplayer"; no screen or status line says "experimental", "prototype", "soon" or "beta" about a shipped feature.
- **Run in the client so far (the owner):** on `47e8bdb`, 2026-12-19, the realm check and one party race of two on Mirage Raceway; in the night of 2026-12-20, after the 1.0.0 package was installed: the menus, a completed solo run on Stormwind, solo runs under way on Undercity and Thunder Bluff, all three on their compressed pictures, and the Party Race screen listing another client's room with its Join button ([evidence](evidence/2026-12-20-release-1.0.0-in-the-client.md)); nine more party races of two on nine other courses, several in one room, none with a refused send, and a solo time that crossed from the other client to his board ([evidence](evidence/2026-12-20-party-races-and-score-exchange.md); the log does not name the build those races ran on). **Not run in the client:** three or more racers, a raid, a party race on Darnassus, Orgrimmar, Scarlet Graveyard or Scarlet Library, a time passed on through a third client, the guild as a way of finding score partners, and the compressed pictures of the tracks that are in neither note. The art's redistribution status is unchanged and unreviewed, at his instruction.
- **On GitHub (2026-12-20, at his instruction "Yes, merge branch, and clean up the branching"):** `main` holds 1.0.0: [pull request 1](https://github.com/PhilForever/AzerothKart/pull/1) merged `claude/party-race` (`5f75ab0`) with a merge commit, `edfd14c`. The 24 other branches there were removed after checking that each was an ancestor of that commit, so `main` is the only branch on GitHub. His push of the same day put the front page and the screenshots on `main` (`327b4c6`). A draft release "Azeroth Kart 1.0.0" is saved there (tag `v1.0.0`, created from `main` when it is published); attaching the ZIP and publishing are his. The ZIP belongs in the draft's "Attach binaries" box, which takes files up to 2 GB (read off the page on 2026-12-20, and GitHub's stated limit for release files); the notes box above it accepts attachments too, with a far smaller limit, and is the likely source of the size refusal he met.
- **Package:** `python scripts/build_release.py` writes `release/AzerothKart-1.0.0.zip` (one top-level `AzerothKart/` folder), the folder it was zipped from and `AzerothKart-1.0.0.json` (every file's SHA-256, the pictures' measurements, the commit). `--pictures original` builds the same package with every picture as in the source tree (`AzerothKart-1.0.0-uncompressed.zip`). `release/` is ignored by Git; a package is built from a commit, never committed.
- **Compressed pictures:** the source tree keeps all its pictures as uncompressed TGA (337 MB; 60 in 1.0.0, 61 since the minimap button's 4 KiB icon). The package turns 16 of the 17 track backgrounds into BLP2 files with DXT1 colour ([scripts/blp.py](../scripts/blp.py)) and changes their names in its copy of `Courses.lua`; every other file is copied byte for byte. Installed size 337 MB → 132 MB; ZIP 126 MB → 38 MB. **With Felwood (after 1.0.0, unreleased):** 95 pictures, 447 MB in the source tree (Felwood's 107); 48 track pictures as BLP. Felwood's thirty-two measure 37.0 to 41.6 dB; `Courses.lua` names only the first of them, whose ending the packager changes, and the other thirty-one take theirs from it (`follows_first`). A package built from the working tree on 2026-12-22 holds 147 files, 150.3 MB installed, ZIP 48.9 MB, and every picture its `Courses.lua` names is in it. **With Mount Hyjal:** 137 pictures, 589 MB in the source tree (its own 142); 88 as BLP, Mount Hyjal's forty at 36.9 to 49.4 dB; a package of 189 files, 176.6 MB installed, ZIP 60.2 MB, every picture its `Courses.lua` names in it. **With Winterspring (1.2.0):** 160 pictures, 671 MB in the source tree (its own 80); 109 as BLP, Winterspring's twenty-one at 36.3 to 41.9 dB; a package of 212 files, 194.9 MB installed, ZIP 69.4 MB, every picture its `Courses.lua` names in it. Why only these and how it was judged:
  - The client reads TGA and BLP. Its own art and the large addons installed beside this one are BLP2 with DXT colour (in the owner's `_forever_` folder: 2,957 BLP files, all BLP2; 637 opaque DXT1). The files written here have the same layout, without the smaller copies (mipmaps) a TGA does not have either; of sixty pictures sampled from the client's own archive (build 1.60.1.71542, headers only), one is stored that way too, with its data in the same place.
  - DXT1 is lossy (two 16-bit colours and two mixes for each 4 × 4 pixels). The track backgrounds are seven tenths of the size and are busy paintings drawn magnified, where the loss does not show: at four times magnification the worst places found were a slight softening of figures a few pixels across (31 to 41 dB PSNR over the sixteen pictures). Karts, outlines, menus, effects and previews are not compressed: they are small in the ZIP and are what a player looks at closely.
  - **Mirage Raceway's background stays uncompressed** (`KEEP_ORIGINAL` in the packager): its flat sand with small bright props is where DXT1 did show (dulled barrels, flags and hazard stripes).
  - Each BLP is decoded again and compared with its source by the packager's own decoder, and by Pillow's BLP reader when installed. `tests/test_release_package.py` covers the encoder, the file layout and the one rewritten file.
  - **The client loads these files.** The package was copied into the owner's live client on 2026-12-20; he played it that night and wrote "The compression worked good." His screenshots show Stormwind's, Undercity's and Thunder Bluff's backgrounds drawn whole ([evidence](evidence/2026-12-20-release-1.0.0-in-the-client.md)). Which of the other thirteen he looked at is not recorded. The uncompressed backgrounds of the build before are still beside the new files in his client, unused, so that restoring one file (`Courses.lua`) goes back to them.
- **Page text:** [release/DESCRIPTION.md](release/DESCRIPTION.md) and [release/CHANGELOG.md](release/CHANGELOG.md); the shipped [README_ADDON.md](../addon/AzerothKart/README_ADDON.md) is the players' readme. The repository's front page is the same facts in a livelier voice, at his request.
- **Screenshots:** [seven of his own from the live client](screenshots/README.md), cropped to the game, for the front page, the addon's page and marketing (the name of the player he was grouped with shows in one: "No reason to cover the name."). They are the only pictures from the client in the repository.

## Current release target (PENDING)

The owner confirmed [ADR 0010](adr/0010-multiplayer-release-priority.md) on 2026-10-20: release follows Codex's mechanical/race/network responsibilities through verified multiplayer and Claude's three ready maps and eight ready karts. Dedicated time trials and ghosts have lower priority and are not prerequisites. This is a scope target, not a release, push, tag, upload or merge authorization. None of the criteria below is marked passed by this planning update.

- [ ] Codex: required deterministic handling, collision, checkpoints/race lifecycle and result reconciliation complete and validated in the integrated release candidate. New solid-obstacle fixtures remain on Test Oval; Mirage Raceway gets none.
- [ ] Codex: actual Forever `C_ChatInfo` transport evidence records sends/receives, loss, throttling, message ordering, latency and a two-client disconnect/reconnect trial. Choose a bounded replication architecture only after the measured gate; no per-frame broadcast assumption.
- [ ] Codex: genuine multiplayer host/join/start/racing/finish behavior and failure handling verified with real clients at the advertised participant count. Test higher counts before advertising them; eight kart assets do not establish eight-player support.
- [ ] Claude: three maps ready, registered to the agreed deterministic track geometry and verified in the target client. The owner-requested three-map count is not fulfilled by an assumed count of current blockouts; record which maps are accepted.
- [ ] Claude: eight selectable karts ready, with correct facing, alpha, animation/tints as applicable and preserved agreed collision footprint. Record the accepted roster; do not infer readiness from files existing.
- [ ] Shared: reviewed integration, required client acceptance, UI/performance budget, compatibility and per-file asset-source/credit review complete; remaining risks stated in the release notes.
- [ ] Shared: clean package/install checks, matching version/TOCs/changelog and explicit owner authorization to publish the reviewed release candidate.

If the real transport gate fails, report the evidence and stop for owner review of the release scope. Ghost challenges are a possible contingency, not completion of this multiplayer release target. The existing [roadmap](ROADMAP.md) retains open acceptance criteria; this checklist does not waive them.

## Developer install

`scripts/install_local.ps1` copies the tested `addon/AzerothKart/` files beneath an explicit, existing **Forever flavor** `Interface/AddOns/` directory. Its target is the `AzerothKart/` child. Supply the parent `AddOns` folder, not the addon folder. The observed developer setup uses `_classic_beta_`; discover the intended installation on the user's machine rather than assuming this path. The helper creates no game path by default and refuses an existing AzerothKart target unless `-Overwrite` is supplied.

From the repository root, preview the operation with the actual authorized AddOns path:

```powershell
.\scripts\install_local.ps1 -AddOnsDirectory 'C:\...\Interface\AddOns' -Overwrite -WhatIf
```

`-WhatIf` performs preflight reads and writes no target, backup or manifest files. The standard `-Confirm` option can prompt before a real operation:

```powershell
.\scripts\install_local.ps1 -AddOnsDirectory 'C:\...\Interface\AddOns' -Overwrite -Confirm
```

Running the helper is a deployment action that requires the session's authorization and any filesystem approval. These examples do not authorize installation, push, publishing or release. Validate source before an authorized install, then reload and confirm TOC loading and `/akart` behavior in the actual client. The fixture suite below does not perform this client verification.

Each real operation gets a unique timestamp/GUID directory under ignored `local-artifacts/install-backups/`. An optional `-BackupDirectory` changes that root; it must remain separate from the source and AddOns trees. The record contains:

- `source.csv`: relative source paths and SHA-256 values.
- `before/` and `before.csv`: the complete prior addon tree and its file hashes, when the target already existed. The backup is hash-verified before the target copy starts.
- `install.json`: source, target, backup path and operation status. `Verified` means every source file matched its copied target hash. `Failed` records a caught error; `Prepared` after interruption means verification did not complete. `Stage`, `BackupVerified` and `TargetCopyStarted` distinguish backup failure from a potentially partial target copy; do not assume every backup path represents a verified backup.

Files are copied by relative path into the target itself, so repeated installs do not create `AzerothKart/AzerothKart/`. Extra target files absent from the source are preserved and reported; inspect the prior-file manifest before any manual cleanup. The helper does not delete files, edit SavedVariables, modify another addon, or automatically roll back. Source/target collisions, overlapping paths and reparse paths are rejected during preflight.

A failure after copying starts can leave a partially updated target. Retain the backup and manifests, inspect the recorded error and compare the relevant files before launching the client. For manual recovery, preserve the current failed target separately, verify the `before/` files against `before.csv`, and copy the saved relative files back into the same addon target. Verify the restored file hashes afterward. Restoring those files does not remove newly added files; review any extras separately rather than deleting the target wholesale. A fresh install has no prior `before/` tree to restore. Recovery remains a deliberate filesystem operation, not a helper guarantee.

The local fixture suite exercises install behavior without using an installed game directory:

```powershell
powershell.exe -NoProfile -File tests/test_install_local.ps1
pwsh -NoProfile -File tests/test_install_local.ps1
```

Use each available PowerShell runtime and record its actual result in `PROGRESS.md`; an unavailable runtime is `NOT RUN`.

## TOC
`AzerothKart_Camelot.toc` and `AzerothKart.toc` are both provided while the live flavor selection is probed. The in-game test must establish actual discovered flavor and TOC priority. Keep duplicate entries synchronized and do not load both in one addon execution.

## Versioning
SemVer for releases and protocol version separately. `0.0.1` was the development scaffold's number until 2026-12-20; the first published version is `1.0.0`. Preserve migration from schema v1, track hash and physics version for ghost compatibility.

## Publishing a version

From the version after 1.0.0 on, **pushing a version tag publishes it**: `.github/workflows/release.yml` runs on GitHub for every pushed tag that starts with `v`. It is the same trigger as ForeverRank's, with another builder: the BigWigs packager used there copies the source tree, which here would ship all 60 pictures uncompressed (337 MB installed), so this workflow builds with `scripts/build_release.py`, the build every local ZIP came from.

What the job does, in order; a failed step stops it there:

1. **Checks** with `scripts/publish_release.py check <tag>` that the tag is `v` plus `AK.version` in `Core.lua`, that both TOCs carry the same `## Version:`, and that [release/CHANGELOG.md](release/CHANGELOG.md) has a non-empty section `## <version>`.
2. **Asks CurseForge** (`publish_release.py curseforge-check`, uploads nothing; since 1.1.0) whether the token works, the project is named and every game version of the TOC's `## Interface:` is known: what would fail step 6 fails here, before anything is published anywhere.
3. **Runs the offline checks**: `validate_project.py`, the Python tests and the Lua 5.1 suite, with the pinned tools (Python 3.12, `requirements-dev.txt`, numpy 2.2.6, Pillow 12.3.0).
4. **Builds** the package. The runner encodes the track pictures itself (524 seconds in the rehearsal below, for 1.0.0's sixteen; Felwood's thirty-two bring 45% more to encode and Mount Hyjal's forty 57% more, so about eighteen minutes at that speed; the whole job took 26 min 53 s for 1.1.0, and Winterspring's twenty-one add about three); a cache would not carry over between tags, because GitHub keeps a tag run's cache for that tag only.
5. **Makes the GitHub release** named "Azeroth Kart <version>", with that version's notes, the install steps and the ZIP. If the release already exists, the ZIP is added when it is missing and left alone when it is there.
6. **Uploads the ZIP to CurseForge** (`publish_release.py curseforge`): display name "Azeroth Kart <version>", type Release, the notes as Markdown, and the game version CurseForge lists for each number of the TOC's `## Interface:` (16001 is 1.60.1, 16002 is 1.60.2; where the name appears under several game version types, the Forever type, 88568, is taken, and an unclear list stops the upload rather than guessing).

**Set up once (the owner's steps):** a CurseForge project with its first file uploaded by hand (that file goes through CurseForge's review); a CurseForge API token stored as the repository secret `CF_API_KEY` (Settings, Secrets and variables, Actions); the project's number as `## X-Curse-Project-ID:` in both TOCs, or as the repository variable `CURSEFORGE_PROJECT_ID`. The token never goes into the repository; the script never prints it.

**Done on 2026-12-20:** the owner created the CurseForge project **Azeroth Kart, number 1890117** (status "New" until a moderator approves it; not public before then; seen public on 2026-12-22) and uploaded `AzerothKart-1.0.0.zip` as its first file, tagged for 1.60.1 and 1.60.2, under review. He stored the token as `CF_API_KEY` (the secret is listed in the repository's settings). The number is in both TOCs as `## X-Curse-Project-ID: 1890117`; `publish_release.py` refuses TOCs that name different projects.

**CurseForge's own packager stays off.** The project's Source tab offers Automatic Packaging from a repository. The owner asked about it on 2026-12-21 with a picture of that tab; the advice given was its option "No automatic packaging". This repository's workflow builds the package and uploads it: the compressed pictures and the package's own `Courses.lua` are not something CurseForge's packager makes, and with both on, each tag would produce two files. Which option he set is not recorded here.

**The setup check** (`publish_release.py curseforge-check`, the workflow's job "Check the CurseForge setup") uploads nothing: it proves the token, names the project and looks up the game version a release would carry. It runs on a push to `main` that changes the workflow, the script or a TOC, and by hand from the Actions page (Release, Run workflow).

**Game versions follow the TOC's `## Interface:`,** a list of one number or more. Live WoW Forever is 1.60.1 (interface 16001); 1.60.2 (interface 16002) is on the test realm since 2026-12-15. Both are named since 1.1.0. When a later patch goes to the test realm, add its number, here and in `validate_project.py`; when a patch has left the live realms, take its number out.

**Each release:** raise the version in `Core.lua` and both TOCs, write the players' notes under `## <version>` in [release/CHANGELOG.md](release/CHANGELOG.md), commit; then one push carries the code and the tag together: `git push --atomic origin <commit>:refs/heads/main <commit>:refs/tags/v<version>` ([why so](#release-120-prepared-2026-12-22)). With `main` pushed already, the tag alone does the same: `git push origin <commit>:refs/tags/v<version>`. **A push to `main` alone never reaches the players.** The run is on the repository's Actions page. A run that fails at the CurseForge step can be re-run from there; its GitHub step then leaves the release as it is.

**Checked offline (2026-12-20):** the script's 17 tests against a stand-in server on the machine (the request's token header, its fields and file, refusals reported without the token, nothing sent without a token or project, a dry run that sends nothing); six deliberate faults in the script, each caught by them; the release step against a stand-in `gh` in its three cases; and the job's check, tests and build in a fresh clone with the pinned tools: the Lua 5.1 suite passed in 2 min 17 s, and the build without any picture cache took 524 s and gave the same 110 files as the package installed in the owner's game. The upload step then sent that ZIP to the stand-in server byte for byte. **Not run on GitHub, and not against CurseForge:** the first run will be the first tag after the setup above.

## CurseForge
- Game/version metadata must be correct for WoW Forever; verify CurseForge target support before uploading.
- Do not publish untested multiplayer functionality; tag pre-alpha dev builds accurately.
- Store API token in CI secret (not repo). Project ID is separate from API token.
- Include public screenshots that show the **actual** running addon, not generated mockups presented as game screenshots.
- Package only the final AddOns/AzerothKart folder, not docs/tests/API secrets.

## Deployment safety
No automatic push/upload/release in timed continuation runs unless explicitly configured and authorized. Keep changelog, manual smoke checklist, and rollback instructions.

## IP/trademarks
Original art and Warcraft III game/community material are accepted project sources under [ADR 0009](adr/0009-warcraft-iii-asset-reuse.md). Follow the per-file provenance, source terms, credit and permission-status ledger; owner direction or another addon's precedent is not a general redistribution grant. Keep unresolved status explicit in the release review. "Azeroth" is Warcraft-related IP; the name is a fan-addon working title and should be checked for compatibility with platform policies prior to promotion. State not affiliated with Blizzard.
