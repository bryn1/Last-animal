# BUILD-result — MC 11311 (act-three quest tracker union)

**BUILD:** commit `f31b4f474b08a4c9f205f346860f2ce439bd2b79` on branch `la/11311`
(worktree `/home/claudecode/Games/la-work/11311`), parent `eeeacc9ddf3e8e9ac2de6b67e107b5091a9cc35c`
(live master at off-branch; `base..commit` = 7 files +217/−13, non-empty). Author
`code (11311) <code@agent-town.local>` via `-c`. **NOT pushed** (card law); master untouched.

## DoD rows (evidence levels)
1. **Fix at the ONE existing idiom** — TESTED. `LiveQuestLine` union leg extended, act three over
   two over one, precedence named in a one-line comment ("newest opened act wins — an act opens
   only when the previous arc completes"). No second mechanism, zero battery diff.
   File: `skeleton/world/WorldDirector.Ui.cs` (213→225 l).
2. **RED-before / GREEN-after as captures** — VERIFIED (this session, images inspected):
   `out/frames/red/quest-row-act3-crop.png` paints "Quest: none" while `q_h_arrival` is Active
   (marker `LA_QUESTLINE_ACT3: FAIL — line=[Quest: none] ... live=True`, unfixed union, gate +
   test NEW-this-card, engine built from that tree); `out/frames/green/quest-row-act3-crop.png`
   paints "Quest: The Hollow — Reach hollow" (`PASS` marker, engine REBUILT between halves).
   Baseline control PASSes both sides — the leg discriminates, it is not vacuous.
3. **Full battery green** — VERIFIED, summary quoted in `out/EVIDENCE.md` §Full gates:
   `RUNTIME_INTEGRATION_TEST: GATE PASS — authoritative runtime path verified …`, rc=0, 0 GATE
   FAIL, `FALL_RECOVERED_CENSUS 2/2`, MODE_SETS GREEN (41 modes, none added), PAIRING 36==36,
   run_mode count 49 = 38 + 11 (battery zero-diff), `out/logs/battery-full.log` 4173 l.
   Full ui gate too: `ui_test.sh` A–L rc=0, tail GATE PASS 1-hit names leg (L)
   (`out/logs/ui-test-AL.log`).
4. **Evidence ends VERIFY_EXIT=0** — VERIFIED: `out/EVIDENCE.md` last line `VERIFY_EXIT=0`,
   value = exit code of `out/verify-11311.sh` captured un-piped (process rc 0,
   `out/logs/verify-run.log`).

## Reading used (named)
Card wording "stale act-two line" is unreachable (act three opens only at act two's
`IsArcComplete`/sync over a completed log); the pre-fix face at the act-three-open state is the
exhausted fallthrough "Quest: none" — banked as the RED capture. The 11295-named gap (act-three
rows never paint) and the capture pin are identical under both readings.

## Laws honoured
Pinned mono engine hash-verified (sha512 == `engine/local.sha512`; `4.7.2.stable.mono.official.ed1daf0bf`
== PIN.txt); fresh-worktree `--import` rc=0; SAVEGATE `/tmp/la-savegate.lock` acquired (holder-code-11311,
long-lived lease) + isolated HOME/XDG for every save-touching run — owner's real `user://savegame.json`
sha256 `fdd1cc43a512…` byte-identical before/after; identity-checked release, lock gone. File hygiene:
`ui_test.sh` 471→523 l SIZE header re-stamped; new test 133 l; no TODOs; LEDGER + ARCHITECTURE rows
landed in the same commit. Did not touch babayaga; did not push.

## Limitations
Act three is opened in the capture on the shipped restore path (FreshOpen) — the live boss-kill
event-edge ordering into act three is MC 11295's covered ground; both roads reach the same
act-three-open state the leg pins. Worktree `/home/claudecode/Games/la-work/11311` + branch
`la/11311` remain for the orchestrator's merge; scratch `/tmp/la11311-home` disposable.
