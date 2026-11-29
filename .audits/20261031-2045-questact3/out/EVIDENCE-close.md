# MC 11311 — act-three quest tracker. Close evidence.
Captured 2026-10-31 by the orchestrator (hermes-standby, VM350). Repo /home/claudecode/Games/last-animal, remote bryn1 = github.com:bryn1/Last-animal, live_branch master. DOCS: LEDGER.md + docs/ARCHITECTURE.md section 6 de-staled in the same commit (f31b4f4); no seat file, roster or registry topology changed.

COMMIT=f31b4f474b08a4c9f205f346860f2ce439bd2b79
BASE=eeeacc9ddf3e8e9ac2de6b67e107b5091a9cc35c

PROBE: grep -c "MC 11311" /home/claudecode/Games/last-animal/skeleton/world/WorldDirector.Ui.cs => ^[1-9][0-9]*$
PROBE: git -C /home/claudecode/Games/last-animal branch -r --contains f31b4f474b08a4c9f205f346860f2ce439bd2b79 => bryn1/master
PROBE: grep -c "q_h_arrival" /home/claudecode/Games/last-animal/skeleton/tests/ui/HudQuestAct3CaptureTest.cs => ^[1-9][0-9]*$

## What was wrong, stated as it is now known (see the card's correction append)
`LiveQuestLine` unioned only the act-one and act-two quest logs, so at an act-three-open state both legs were exhausted and the tracker painted `Quest: none` — the final act's rows never painted. The card's wording said a *stale act-two* line; that state is product-unreachable (act three opens only over a completed act two) and the correction is named on the board, in the commit message, in the LEDGER row and in both verdict files. Same defect, wrong symptom — ruled independently by the adversarial phase from the state machine, not just by the builder.

## DoD row 1 — union fix at the existing idiom | VERIFIED
Existing ternary in `skeleton/world/WorldDirector.Ui.cs` extended with an act-three leg, precedence act3 > act2 > act1 named in a one-line comment; read-side only, `_quests` keeps its shipped act-one identity (named in the restamped doc-comment and the LEDGER row). No new field, signal or save field; the battery file's diff parent→head is zero lines.

## DoD row 2 — before/after frames | VERIFIED, and seen by me
`.../out/frames/red/quest-row-act3-crop.png` paints `Quest: none`; `.../out/frames/green/quest-row-act3-crop.png` paints `Quest: The Hollow — Reach hollow`. I opened both crops myself rather than taking the log's word. All three load-bearing artifacts are now committed to the repo (`.audits/` is gitignored, so a citation there would not have survived the host — cause filed as MC 11840; banking follows existing precedent in this repo).

## DoD row 3 — full battery green | TESTED (three separate runs, none of them the builder's log quoted back)
Builder ran it; the tester re-ran it as its own run (rc=0, 49 modes, 0 GATE FAIL, tail GATE PASS, census 2/2, MODE_SETS GREEN 41 with no mode added, PAIRING 36==36, raw 21,213-line transcript banked); the adversarial auditor audited the logs and named its own limit — it could not cold-rerun because the tester held the savegate and repo law forbids touching a foreign holder.

## DoD row 4 — EVIDENCE VERIFY_EXIT | VERIFIED, my own run
`.../out/verify-11311.sh` executed by me on the merged tree this session:
  `MC11311-VERIFY: PASS — act-three tracker leg green (baseline control + act-three-open pin + pixel bars)` → `VERIFY_EXIT=0`
The exit code is taken from the gate process, never from a pipe tail.

## Gate red-capability | VERIFIED by the tester, not asserted
Reverting ONLY `WorldDirector.Ui.cs` to the parent in a scratch tree drives both the run gate (`VERIFY_EXIT=1`, marker `line=[Quest: none] act3Active=q_h_arrival`) and the full shipped `ui_test.sh` A–L (rc=1, red exactly at leg L, A–K green). A note the tester earned: the pixel bar alone does NOT discriminate — the semantic marker is the pin, and it is correctly ordered ahead of it.

## Boundaries | TESTED by the tester's own probes
act-two open → act-two row; exhausted → `Quest: none` (no fallthrough regression); synthetic act3+act2 overlap → act3 wins; act-one identity runtime-checked (`q_boss` Completed reads through `Quests`, its table holds `q_intro`, boot face unchanged).

## Law compliance
Pinned mono engine hash-verified against `engine/PIN.txt` / `engine/local.sha512` (a non-mono editor loads zero C# and still prints green). SAVEGATE held with identity and released by each session that held it; every save-touching run under an isolated HOME/XDG — the owner's real `savegame.json` is byte-identical before and after (sha256 `fdd1cc43a512…`, re-read by me). Commits authored via per-invocation `-c user.name="code (11311)"`, never bare `git config`. `/home/claudecode/Games/babayaga` untouched — different live session.

## Ship state
`la/11311` fast-forwarded into master; master pushed `eeeacc9..dbf2e08` to bryn1/master (fix commit f31b4f4 plus dbf2e08 banking the evidence). Containment, not equality, was checked: `git branch -r --contains f31b4f4` → `bryn1/master`.

## Three findings this run named, deliberately NOT fixed here
- `ui_test.sh` is 523 lines with an accurate header reason — one concern, ceiling earned, but the architect named a watch-line so the next grower must re-justify or split.
- Builder's banked `battery-full.log` is a filtered save (4,173 lines) rather than the raw 21,213 — markers all match; noted for a hygiene batch, not blocking.
- Three pre-existing driverless `ci/*.sh` scripts (`bridge_mvp_test.sh`, `determinism_cmp.sh`, `sky_real_mount_probe.sh`).
- Worktree `/home/claudecode/Games/la-work/11311` is to be removed with its branch, riding MC 11620's standing orphan sweep rather than a new scheme.

CLEANUP: deleted the tester's 545 MB scratch under `.tmp/test11311/` (three engine worktree builds) and the save-bak, per the architect's named dispositions; KEPT as evidence the banked frames, the run logs, `EVIDENCE.md`, the gate script and the owner-save sha pair. Nothing outside this run's dir deleted; the merged worktree removal is listed above as MC 11620's action rather than performed unilaterally under another card's sweep.

VERIFY_EXIT=0
