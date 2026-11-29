# MC 10103 — EVIDENCE — launch_linux_smoke.sh stale-shared default + F-B vendored truth

Card (verbatim acceptance): *"bare `bash tools/launch_linux_smoke.sh` with SMOKE_OUT_DIR unset CANNOT write into any [pre-existing run dir]"*.
Base: master `72d3d0a` (where the orchestrator measured the defect: `skeleton/tools/launch_linux_smoke.sh:19`
defaulted `SMOKE_OUT_DIR` to `/home/svarkor/last-animal/.audits/202609251217-45babbbb`).
Branch: `la/10103` (branch push only — master untouched). Worktree `/home/claudecode/la-work/10103`.

## DoD row 1 — the fix (3 files, +39/−11)

1. `skeleton/tools/launch_linux_smoke.sh`: bare run derives a **fresh run-unique dir** under
   `$PROJ/.audits/` via `mktemp -d "$PROJ/.audits/$(date -u +%Y%m%d%H%M)-launch-linux-smoke.XXXXXX"`
   — the repo's existing mktemp idiom (pattern at `ci/smoke.sh:74`, `-d` form at `ci/ui_test.sh:235`,
   no second mechanism authored). Any run whose capture PNG already exists **refuses by name and exits 1**
   unless `SMOKE_FORCE=1`. `SMOKE_OUT_DIR=<dir>` override behaves exactly as before (dir used verbatim).
   The refuse-check precedes the binary/helper checks (fail-fast, cheap RED). Zero host paths: `grep -c /home/ …` = 0.
2. `skeleton/docs/build-and-run.md` (F-B): the "binary is vendored one level above the repo" claim rewritten
   to the clean-clone truth — engine dirs are gitignored, a clean clone carries only `engine/PIN.txt` +
   `SHA512-SUMS.txt` + `engine/local.sha512`; fetch + checksum-verify + extract, or export `GODOT=…`.
3. `docs/verifications/10026.3/DESIGN.md:8`: historical mention kept, absolute host path replaced with a
   dated pointer naming this card (replace, do not delete history).

## DoD row 2 — GREEN leg, run for real (engine `4.7.2.stable.mono.official.ed1daf0bf`, checksum-verified
against committed `engine/local.sha512` `1855960b…`; `--import` rc=0; `ci/export_check.sh` Linux rc=0 →
`build/LastAnimal.x86_64` 119,990,896 B — prerequisite artifacts, logs `out/import.log` `out/export-check.log`)

Two BARE runs (`SMOKE_OUT_DIR` unset, `cd skeleton && bash tools/launch_linux_smoke.sh`, HOME/XDG isolated):

| run | `.audits/` before run | rc | printed capture path | bytes |
|---|---|---|---|---|
| 1 | `[]` (absent→created by the run) | 0 | `.audits/202610282059-launch-linux-smoke.PvTzCT/linux-smoke-capture.png` | 194,593 |
| 2 | `[202610282059-…PvTzCT]` | 0 | `.audits/202610282100-launch-linux-smoke.PGsboC/linux-smoke-capture.png` | 195,777 |

Both print `LAUNCH_LINUX_SMOKE: RESULT=PASS`. The paths did NOT exist before each run (BEFORE-listings above;
run 1's dir is the first entry `.audits/` ever held in this worktree). Captures are NOT byte-identical
(sha256 `93e130b7…` vs `bfdedb1f…`) — the tells of real distinct captures, not a canned green.
Logs `out/green-run1.log` `out/green-run2.log`; PNGs `out/green-run1-capture.png` `out/green-run2-capture.png`.

## DoD row 3 — RED leg, same instrument (`out/red.log`, `out/force.log`)

Pre-created the capture the run would target, ran the same script:

```
RED_RC=1 (expect non-zero)
LAUNCH_LINUX_SMOKE: FAIL: capture already exists: …/red-target/linux-smoke-capture.png — refusing to
overwrite an existing capture (MC 10103); re-run with SMOKE_FORCE=1 to overwrite
RED: planted capture still intact: PLANTED-NOT-A-REAL-CAPTURE mc10103
```

Force leg proves the refusal is real and force-gated: `SMOKE_FORCE=1 GUI_HELPER=/bin/true` BYPASSES the
refusal and goes RED at a LATER rule (`expected 'RESULT=PASS' from graphical-test-helper`) — a missing
refusal could not produce that specific later-rule failure, and the planted bytes survived (stub helper
writes no PNG). A check not seen failing is not a check: seen failing above, and re-run by verify.sh
checks 6–8 each time.

## DoD row 4 — grep-to-zero + vendored truth

```
$ cd /home/claudecode/la-work/10103 && grep -rn "/home/svarkor" skeleton/ docs/ ; echo rc=$?
rc=1        # ZERO hits (base had exactly 2: the script default + DESIGN.md:8 — both replaced)
```

LEDGER.md is at the repo root, OUTSIDE the grepped paths, and KEEPS its 3 historical mentions by design
(replace, do not delete history — the card's own exemption). `ci/toolchain.sh`'s script COMMENT still says
"vendored" — not touched: the card names `docs/build-and-run.md` as the doc carrying the claim (scope row:
one concern, no battery edits). F-B truth now in the doc: engine NOT in git; pin + checksums are; fetch +
verify (`engine/local.sha512`) + extract, or `export GODOT=…`.

## DoD row 5 — landing

Branch `la/10103` off `72d3d0a`, commit authored `code (10103) <code@agent-town.local>` (git -c, never git config),
pushed to origin by sha-refspec. SHA: see branch head (also in the parent report). SHA is the 40-char head of `la/10103`.

## Environment / law compliance

- xvfb-run present (`/usr/bin/xvfb-run`); the script's own helper path was used (the helper starts its own Xvfb).
- SAVEGATE: mkdir-mutex `/tmp/la-savegate.lock`, holder `code (10103) … acquired=2026-10-28T20:52:58Z` (acquire
  waited on a foreign holder that released at intake; foreign holder never clobbered). Every save-touching run
  (import, export, both bare game launches) ran with `HOME`/`XDG_DATA_HOME` isolated under this evidence dir —
  shared saves never writable by any run. Identity-checked release in `out/savegate.log`. All 3 host save files
  `sha256sum -c` OK byte-identical before→after (`out/host-save-before.sha256`).
- Engine restored per `engine/PIN.txt` law: zip SHA512 verified against committed `engine/local.sha512`
  before extraction; fresh-worktree `--import` run rc=0 (attempt 1).

## Readings (ambiguities, named)

- "the script's documented equivalent": the script's header always said "this run's audit dir"; I made that true
  under the repo-root `.audits/` convention (workspace-convention) instead of `/tmp` — DoD row 2 names `.audits/`.
- "No absolute host paths in any default": read as host-specific home paths (`/home/svarkor` class). The
  `GUI_HELPER` default `/usr/local/bin/graphical-test-helper.sh` is the FHS-standard system location the helper's
  own header documents as its deployed copy — kept (scope row: minimal change).
- The refuse-overwrite rule guards the capture FILE (`linux-smoke-capture.png`), which is the evidence lost in the
  named incident; a fresh mktemp dir structurally can never pre-hold one, so bare runs are additionally immune by construction.

## Re-check

`bash /home/claudecode/Games/la-work/10103-evidence/verify.sh` — 12 checks (fix shape, grep-to-zero, RED re-run,
GREEN artifacts, save byte-identity), no engine needed. Last banked run: CHECK 1–12 all PASS, FAILS=0, and:

VERIFY_EXIT=0
