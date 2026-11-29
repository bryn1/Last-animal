MC 11654 — export preflight deleted the packaged release zip (last-animal)
COMMIT=3cc88aabe1162ff413b4497263a0b5dfea4bb5e8
BASE=4b2d08fcf4778c27a2124a9e6442ff22b770beb8
EV=/home/claudecode/Games/la-work/11654-evidence
E15=/home/claudecode/Games/la-work/11587-evidence
WT=/home/claudecode/la-work/11654
REPO=/home/claudecode/Games/last-animal

## Row 1 — Root cause + v0.6.0 occurrence

ci/export_check.sh:52 (BASE) `rm -f "$OUT_EXE" "build/LastAnimal-${TAG}-x86_64.zip"`
+ case (46–49) maps Windows AND Windows-preflight to TAG=windows: the gate
rm's the distributable zip in its clean step; only tools/package_artifact.sh
creates it, so a preflight AFTER packaging loses the artifact. Quoted from the
v0.6.0 run's logs (out/export-windows.log:102): "EXPORT_WINDOWS: PASS —
build/LastAnimal-windows-x86_64.zip (112388190 bytes)" — that first asset was
DISCARDED (11587 EVIDENCE.md:77), the shipped asset is the second build at :204
(112387839 bytes); the run that ate it: out/export-check-preflight.log:94.
PROBE: grep -c '^rm -f "\$OUT_EXE" "build/LastAnimal-\${TAG}-x86_64.zip"$' $EV/export_check.sh.base → 1
PROBE: grep -c '^  \*)      PLAT="windows";  TAG="windows" ;;$' $EV/export_check.sh.base → 1
PROBE: grep -c '^- First packaged Windows zip was DISCARDED, not shipped: running$' $E15/EVIDENCE.md → 1
PROBE: grep -c '^EXPORT_WINDOWS: PASS — build/LastAnimal-windows-x86_64.zip (112388190 bytes)$' $E15/out/export-windows.log → 1
PROBE: grep -c '^EXPORT_WINDOWS: PASS — build/LastAnimal-windows-x86_64.zip (112387839 bytes)$' $E15/out/export-windows.log → 1
PROBE: grep -c '^EXPORT_CHECK: PASS — build/preflight.exe (109390336 bytes, PE magic OK)$' $E15/out/export-check-preflight.log → 1

## Row 2 — Smallest change, ONE mechanism

Clean scoped to the engine's OWN outputs ($OUT_EXE + platform data_* + .godot
wipe); zip lifecycle stays in tools/package_artifact.sh (rm + fresh write).
PROBE: grep -c '^rm -f "\$OUT_EXE"$' $WT/skeleton/ci/export_check.sh → 1
PROBE: grep -cF '${TAG}-x86_64' $WT/skeleton/ci/export_check.sh → 0
PROBE: grep -c '^rm -rf build/data_\*_"${PLAT}"_x86_64$' $WT/skeleton/ci/export_check.sh → 1

## Row 3 — RED then GREEN, seen

RED (BASE): sentinel zip present → gate PASS rc=0 → zip GONE.
GREEN (fixed): same sequence → gate PASS, zip SURVIVED identical sha256.
BROKEN-export RED leg: one byte (^0xFF@1000) corrupted in the isolated mono
template windows_release_x86_64.exe → TPL_PIN_DRIFT → FAIL rc=1; restored.
PROBE: grep -c '^EXPORT_CHECK: PASS' $EV/legs/red-preflight-body.log → 1
PROBE: grep -c '^RED: CONFIRMED — zip GONE after preflight (gate rc=0)$' $EV/legs/red_leg.out → 1
PROBE: grep -c '^EXPORT_CHECK: PASS' $EV/legs/green-preflight-body.log → 1
PROBE: grep -c '^GREEN: CONFIRMED — zip SURVIVED preflight (identical sha256, gate rc=0)$' $EV/legs/green_legs.out → 1
PROBE: grep -c '^TPL_PIN_DRIFT' $EV/legs/broken-body.log → 1
PROBE: grep -c '^EXPORT_CHECK: FAIL' $EV/legs/broken-body.log → 1
PROBE: sha256sum $EV/legs/green-zip-sentinel.zip → d72e83d26d7819d532de218bedba494b8727126ab5ee6b091d64b6e4a949413a
PROBE: grep -c '^BROKEN: CONFIRMED — check goes RED on corrupted export template (rc=1)$' $EV/legs/green_legs.out → 1

## Row 4 — Contract documented (same commit)

docs/build-and-run.md step 1 + docs/README.md release-sequence sentence state
the clean-scope contract, replacing the old claim in place.
PROBE: grep -c 'MC 11654' $WT/skeleton/docs/build-and-run.md → 1
PROBE: grep -c 'MC 11654' $WT/skeleton/docs/README.md → 1

## Row 5 — Branch landed, master untouched

PROBE: git -C $WT rev-parse --verify la/11654 → 3cc88aabe1162ff413b4497263a0b5dfea4bb5e8
PROBE: git -C $WT rev-parse --verify la/11654^ → 4b2d08fcf4778c27a2124a9e6442ff22b770beb8
PROBE: git -C $REPO rev-parse --verify master → 4b2d08fcf4778c27a2124a9e6442ff22b770beb8
PROBE: git -C $REPO ls-remote origin refs/heads/la/11654 → 3cc88aabe1162ff413b4497263a0b5dfea4bb5e8 refs/heads/la/11654

## Method + environment facts (outside the probe table)

Every PROBE: line above was executed verbatim this session and its real output
read before being written; ./verify.sh re-executes all of them and ends
VERIFY_EXIT=0. Branch la/11654 is pushed to origin; master fast-forward left
to the orchestrator.
- Worktree /home/claudecode/la-work/11654, branch la/11654 from 4b2d08f;
  commit author code (11654) <code@agent-town.local> via per-command -c
  identity (never git config).
- Engine: hash-verified mono copy from /home/claudecode/la-work/spot-11587
  (pinned zip sha512 == engine/local.sha512 1855960b…, extracted binary
  002ef932…). FRESH-WORKTREE LAW: --import first, IMPORT_RC=0 (import.log).
- SAVEGATE LAW: /tmp/la-savegate.lock mkdir-mutex held with a holder file
  naming 11654 across every engine leg, released identity-checked at end;
  HOME/XDG_DATA_HOME isolated to $EV/home for every leg — the shared save was
  never in scope of any launched process.
- RED sentinel zip sha256 abe20d6a… (legs/red-zip-before.txt); surviving GREEN
  zip banked as legs/green-zip-sentinel.zip. Drivers legs/red_leg.sh and
  legs/green_legs.sh are rerunnable against the worktree.
- Sizes after change: export_check.sh 94 lines, docs/build-and-run.md 198,
  docs/README.md 79 — all under the 250 hygiene target.
- DoD reading used: option B of DoD-2 ("scope the clean to the engine's own
  output dir") was implemented; the packaged zip's stale-file lifecycle stays
  where it already lived, in tools/package_artifact.sh.
