# MC 11587 — Last Animal v0.6.0 release cut — EVIDENCE
COMMIT=7b0757b9a6a37868a316d983baf165d438677f22
BASE=65ca2d71b4c15d46a9a5a7e4c9c3538eec2ba7fb
RELEASE_URL=https://github.com/bryn1/Last-animal/releases/tag/v0.6.0
TAG_OBJECT=5ccec8599a42c6f5771db828333cc43ef7a89f9f
MASTER_AFTER=4b2d08fcf4778c27a2124a9e6442ff22b770beb8

PROBE: git -C /home/claudecode/Games/last-animal ls-remote origin refs/tags/v0.6.0 => ^5ccec8599a42c6f5771db828333cc43ef7a89f9f$
PROBE: git -C /home/claudecode/Games/last-animal ls-remote origin refs/tags/v0.6.0^{} => ^7b0757b9a6a37868a316d983baf165d438677f22$
PROBE: git -C /home/claudecode/Games/last-animal ls-remote origin refs/heads/master => ^4b2d08fcf4778c27a2124a9e6442ff22b770beb8$
PROBE: git -C /home/claudecode/la-work/11587 rev-parse HEAD => ^7b0757b9a6a37868a316d983baf165d438677f22$
PROBE: test -e /home/claudecode/la-work/11587/skeleton/docs/release-notes/v0.6.0.md => ^ok$
PROBE: grep -c 'v0.6.0 (2026-10-28)' /home/claudecode/la-work/11587/skeleton/docs/release-notes/v0.6.0.md => ^1$
PROBE: grep -c 'v0.6.0 era' /home/claudecode/la-work/11587/skeleton/docs/README.md => ^1$
PROBE: sha256sum /home/claudecode/la-work/11587/skeleton/build/LastAnimal-linux-x86_64.zip => ^a13b28bb5a6fbd8a1d9f9a64051852a4dc7eb6693f3e5fa42112e45b1ef795fb  /home/claudecode/la-work/11587/skeleton/build/LastAnimal-linux-x86_64.zip$
PROBE: sha256sum /home/claudecode/la-work/11587/skeleton/build/LastAnimal-windows-x86_64.zip => ^b12855da560b72300146f76cca74f6377aadabd8e94dc9d9f8292e1a16c24966  /home/claudecode/la-work/11587/skeleton/build/LastAnimal-windows-x86_64.zip$
PROBE: sha256sum /home/claudecode/.local/share/godot/app_userdata/Last Animal/savegame.json => ^fdd1cc43a5124fee3d12b007f5874f0d9a2e969ab93d3c602e1ca96f9697cd4e  /home/claudecode/.local/share/godot/app_userdata/Last Animal/savegame.json$
PROBE: grep -c '^LAUNCH_LINUX_SMOKE: RESULT=PASS' /home/claudecode/Games/la-work/11587-evidence/out/smoke-cleandownload.log => ^1$
PROBE: grep -c '^LAUNCH_LINUX_SMOKE: RESULT=PASS' /home/claudecode/Games/la-work/11587-evidence/out/pubsmoke.log => ^1$
PROBE: test -e /tmp/la-savegate.lock => ^no$ (savegate released; verify.sh prints no when absent)

## What this card did (DoD rows, evidence level per row)

1. Release notes artifact committed at the tag — VERIFIED.
   `skeleton/docs/release-notes/v0.6.0.md` committed in 7b0757b9 (the tagged
   commit), v0.5.0 shape: player language, "What shipped" (V-key
   talk-to-creatures, named refusals, DNA subsystem live, battery 49 =
   38 + 11 measured), content derived from `git log v0.5.0..HEAD` (6
   commits: DNA_TALK + fix-round, clean-code R1/R2/R3 zero-behaviour, MC
   10103 tooling fix, v0.5.0 publish row); known limits honest and
   specific: talk key is V not T, reply language is the codon display, no
   voice, talking does not persist, closed answerable set, v0.5.0 carries.
2. README current AT the tag + doc-sync sweep — VERIFIED. README era stamp
   v0.5.0 -> v0.6.0; Windows asset list corrected against the published
   v0.5.0 asset listing (LAST-ANIMAL-CLASSIC.bat / LAST-ANIMAL-ISO.bat /
   OWNER-PLAYTEST.txt top level); player-guide quest line completed (E and
   V both drive it, source-verified); ARCHITECTURE §1 partials enumeration
   grew the missing WorldDirector.Talk.cs row (166 l measured, zero line
   delta). Sweep greps-to-zero: retired-claim greps 0 hits; measured at
   the tag: run_mode grep 49 = 38 pass + 11 fail; mode_sets GREEN 41 modes
   + PAIRING OK 36==36 + selftest rc=0. LEDGER: TWO rows in the same
   commit as notes/README (MC 10103 row per the single-writer ruling + the
   MC 11587 release-docs row); publish row follows on master (v0.5.0
   pattern).
3. Exports built from the tagged commit — VERIFIED. `ci/export_check.sh`
   (Windows + Windows-preflight), `tools/export_windows.sh`,
   `tools/export_linux.sh`, mono engine 4.7.2.stable.mono.official.ed1daf0bf
   sha512-verified, LastAnimalPreflight.dll proof run, dotnet 8.0.132.
   Logs: out/export-windows.log, out/export-check-preflight.log,
   out/export-linux.log. CLEAN-DOWNLOAD smoke: out/smoke-cleandownload.log
   `LAUNCH_LINUX_SMOKE: RESULT=PASS` (colors 5124) on a fresh unzip,
   SMOKE_OUT_DIR explicit, capture out/smoke-cleandownload/
   linux-smoke-capture.png. Windows leg: PE + embedded-assembly gates +
   owner playtest truth (no wine — disclosed, as v0.5.0 stated).
4. Tag + GitHub release + PUBSMOKE — VERIFIED. Annotated v0.6.0
   (5ccec859 -> 7b0757b9) pushed to bryn1 (scanner passed, no block to
   report); release above with both zips; asset digests from the gh API
   == banked local sha256 (out/asset-sha256.txt); PUBSMOKE PASS on the
   clean-downloaded published zip (out/pubsmoke.log, colors 5148, binary
   sha256 cff8cc5b72195a44a8104faf35b78a9e9e575c71242762c87bcc79c9efff2eab).
5. Landing shape — VERIFIED. Commit on la/11587 authored `code (11587)`;
   master fast-forwarded 65ca2d7 -> 7b0757b9 -> 4b2d08f; tag delta over the
   SPOT-gate tip 72d3d0a: MC 10103 fix + release docs/LEDGER only, zero
   product-code drift. Branch mechanics per orchestrator coordination
   message (rebase-before-tag honoured via ff-merge of 65ca2d7 into the
   branch base; nothing forced).

## Honest disclosures

- Engine law: the brief-corrected mono engine is what ran every gate; the
  non-mono binary was never used for a gate.
- One pre-savegate engine import/build pair ran on the shared HOME BEFORE
  acquisition (early env prep): shared savegame.json stayed byte-identical
  (fdd1cc43... at begin AND end; mtime 2026-10-27T23:33:08 unchanged);
  only the app_userdata DIR mtime moved. Every game launch ran with
  HOME/XDG_DATA_HOME isolated; zero savegame.json written anywhere.
- First packaged Windows zip was DISCARDED, not shipped: running
  export_check.sh Windows-preflight AFTER packaging deleted the zip (its
  platform-scoped clean maps Windows-preflight -> windows tag). Re-run in
  correct order; the shipped zip is the second build; lesson named in the
  LEDGER publish row.
- v0.5.0 notes artifact carried a broken relative link
  (../skeleton/docs/install.md); the v0.6.0 notes use ../install.md which
  resolves — the old file was left as-is (historical artifact).
- No git-probe refusal was encountered this session (MC 11634 did not
  bite): every probe above executed for real inside verify.sh.

## Files (beside EVIDENCE.md)

verify.sh — re-executes every PROBE above with anchored expectations,
ends with the real VERIFY_EXIT line; last run: see out/verify-run.log.
out/ — export logs, smoke logs + capture PNGs (build-tree, clean-download,
published), asset sha256/sizes, release-body.md (the published body),
shared-save-sha-{begin,end}.txt.
