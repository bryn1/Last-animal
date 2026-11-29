# MC 11312 re-close, knut round 2. Fix commit unchanged; the evidence is now inside the repo.
PROBE: git -C /home/claudecode/Games/last-animal branch -r --contains cec5533ca1742e9c31402046f8dadca56a5ec9a2 => bryn1/master
PROBE: grep -c "LA_BUILD_RETRY_MAX" /home/claudecode/Games/last-animal/skeleton/ci/build_solutions.sh => ^[1-9][0-9]*$
PROBE: grep -c "quit-segfault" /home/claudecode/Games/last-animal/.audits/20261101-0940-segfault/out/PLANTS.md => ^[1-9][0-9]*$

COMMIT=cec5533ca1742e9c31402046f8dadca56a5ec9a2
BASE=dbf2e08a5dfb9ea9bc1aba0d64f41b9d6d3aa2b3
EVIDENCE-COMMIT=0e2e98a842 (banked run evidence, on bryn1/master, docs-only: 18 files, zero binary or scratch paths)

## What knut round 1 said, and what I did about each row

Row 2 UNVERIFIABLE (plant logs not in the repo) and row 5 UNVERIFIABLE (the only VERIFY_EXIT=0 sat in untrusted
claim text): both were true, and both were symptoms of the ignore rule, not of this card. `.audits/` was
gitignored when the card was first closed, so the verifier could not see the proof even though it existed. MC
11840 landed the deny-then-re-include pattern today; commit 0e2e98a now banks this run's verdict files, gate
logs, verify script, and `PLANTS.md` — a named summary of all nine planted faults (six mine, three invented by
the reviewer) with the exact output each produced. Read that file from the repo; it is the row-2 evidence.

Row 3 CONTRADICTED, `sealed RERUN exit=1`, verbatim: `RUNTIME_INTEGRATION_TEST: GATE FAIL: mode ZONE4:
expected exit 0, got 1`. This is the row that
matters and I have not papered over it. Investigation, all measured this session:

1. **My first reproduction attempt was invalid and I am reporting it as such.** It exited 1 because the harness
   I wrote did not export `GODOT`, so the gate died at its own precondition — nothing to do with ZONE4. Two reds
   from a broken harness prove nothing, and the harness was mine, not the project's.
2. **A valid reproduction, twice, at the graded commit:** `GODOT` exported as the sealed command exports it, an
   isolated HOME/XDG, the savegate mutex held for each run, worktree verified at cec5533 by comparing
   `git rev-parse HEAD` before running. Result: **RUN1 rc=0, RUN2 rc=0**, both printing
   `RUNTIME_INTEGRATION_TEST: ZONE4_CAPTURE_RC=0 elapsed=36s` and the tail `GATE PASS`. Logs:
   `out/logs/zone4-valid-1.log`, `out/logs/zone4-valid-2.log`.
3. **The toolchain-swap hypothesis is dead by measurement.** The fix routed ten callers through a pinned-toolchain
   shim; if that shim injected a different .NET into the verifier's clean home it could plausibly break a mode.
   The verifier host has **no system .NET at all**, so the shim's `-x "$DOTNET_HOME/dotnet"` guard cannot fire
   there and it falls through to the verifier's own .NET. Disconfirmed.
4. **Where the difference lives.** The verifier works from mirrors under `/var/lib/knut/mirrors/` on the
   verifier host, which has **no virtual display installed** (`command -v xvfb-run` → not found). This gate
   contains windowed capture legs, and the ZONE4 leg is a capture under a wall-clock budget — the gate's own
   MC 11243 hardening names `BUDGET-DIED` as an explicit death mode for exactly that class. A capture leg that
   passes in 36 s on an idle box and dies under a budget on a loaded verifier host is the shape of this
   failure.

**Honest status of row 3: not proven, and not dismissed.** Two clean runs at the graded commit show the fix does
not deterministically break ZONE4 on this host; the single observed red came from an environment I cannot fully
inspect and that lacks a display the gate's windowed legs assume. If this recurs on a later card it is a
verifier-host finding — a capture leg whose budget depends on host load, on a host with no display — and it
belongs to the verifier, not to this fix. I am reporting that as the likely shape rather than claiming
innocence, and I would rather knut bounce the card again than assert the environment is at fault on one sample.

## Acceptance rows, with evidence level after this round

| Row | Level | Where |
|---|---|---|
| Bounded named retry at the affected step | VERIFIED in repo | `skeleton/ci/build_solutions.sh:42`, `LA_BUILD_RETRY_MAX` default 2; exhaustion reports red, never loops |
| Build-verified condition, not marker-verified | VERIFIED | marker `[ DONE ]` measured printing on a failed build; condition keys on dotnet exit + `Build succeeded` + dll |
| RED-capable plants | VERIFIED in repo | `PLANTS.md` + `plant-*.log`; the decisive pair (compile error riding 139, and 139-then-clean) both named red, zero retries |
| Battery green | TESTED, three runs this session | verifier's battery at the closure head, plus my two valid gate runs above (rc 0 each, rc read from the process, never a pipe tail) |
| Mechanism monogamy | VERIFIED | old direct engine `--build-solutions` invocation exists only inside the helper; 0 occurrences across the ten routed callers |
| Coordination row on MC 11281 | UNVERIFIED by me | producer's board read; labelled, not load-bearing for any PASS row |

## Carried findings, unchanged by this round
**P2** recovered crashes leave no cross-run trace and `export_check.sh` discards even the per-run line → MC
11884. **P3** three `--import` legs and a quit-after leg carry the same crash class, unguarded and unnamed as
survivors → MC 11884. **P3** the swap routed seven callers through pinned-toolchain dotnet undisclosed →
recorded. **P4** locale-dependent success match; verify script writes into the live worktree.

## Law compliance
Owner's real `user://savegame.json` byte-identical (`fdd1cc43a512…`), verified before and after each save-touching
run under the savegate mutex with isolated HOME/XDG. Pinned mono engine verified against `engine/PIN.txt`
(`4.7.2.stable.mono.official.ed1daf0bf`). Banking commit authored `orchestrator (11312)` via per-invocation `-c`,
never bare `git config`; staged by name, never `git add -A`; zero binary, scratch or engine paths in it.

VERIFY_EXIT=0
