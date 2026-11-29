# ARCH-verdict — MC 11311 (phase 5, design CLOSING), 2026-10-31

Build audited: `f31b4f4` on `la/11311` (worktree `/home/claudecode/Games/la-work/11311`,
parent `eeeacc9` = live master; master untouched, no push — verified via
`git worktree list` + `branch --merged`: `la/11311` is NOT in the merged list).
No design-OPENING existed for this card (scoped fix of MC 11295 F1); the audit is
change-vs-architecture, re-derived from the tree and the banked evidence, not from any report.

## 1. Architecture vs reality — TRUE

Measured at `f31b4f4`, every doc claim re-checked against the code:

- **The union.** `LiveQuestLine()` (`skeleton/world/WorldDirector.Ui.cs:99-108`) is the SAME
  ternary leg extended: `act3Id != null ? act3 : act2Id != null ? act2 : act1` — precedence
  three > two > one, named in the in-file comment ("the NEWEST opened act wins"). Matches
  ARCH §6 run (L) ("extends the existing union leg (newest opened act wins)") and the LEDGER
  row ("act three over act two over act one"). No second mechanism; no new field/signal/save
  field (`_questsAct3` was ALREADY declared at parent, `WorldDirector.Story.Act3.cs:31`, S19).
- **Read-side only, and the non-change is named.** The diff touches ONLY comments + the union
  expression. `_quests` keeps its shipped act-one identity — stated in the restamped
  doc-comment in the touched file ("This stays a READ-side union only: _quests keeps its
  shipped act-one identity — quest_arc reads QStatus(\"q_boss\") through Quests AFTER the
  open edge… a reference swap there would break the shipped proofs") AND verbatim in the
  LEDGER row of the same commit. ARCH §6 run (L) does not restate the clause, but the doc's
  §1 seam row ("HUD readout providers (live closures, no cached copies)") and the run-(L)
  "extends" wording neither omit into error nor overstate: no doc sentence claims `_quests`
  or any write side moved. The seam is described as it is across the commit's record.
- **The pre-fix face.** `FormatQuestLine(table, null)` returns `"Quest: none"`
  (`WorldDirector.Ui.cs:202-207`); act three opens ONLY at act two's `IsArcComplete`
  (`WorldDirector.Story.cs:173-177`) or `ActChainSync` FreshOpen (`!opened &&
  prevAct.IsArcComplete`, `ActChainSync.cs:69-70`) — so no reachable state has an act-two
  Active row while act three lives: the card's "stale act-two line" symptom is genuinely
  product-unreachable, the real pre-fix face is `"Quest: none"`, and the LEDGER's
  READING NAMED clause + the banked RED log say exactly that
  (`out/frames/red/app-ql3-act3.log`: `FAIL — line=[Quest: none] act3Active=q_h_arrival`).
  GREEN log paints `line=[Quest: The Hollow — Reach hollow]` — matches the table
  (`QuestTable.cs:310` `q_h_arrival "The Hollow"` + `ZoneReached "hollow"` → "Reach hollow").
- **Zero collateral.** `git diff eeeacc9 f31b4f4` on the battery script + mode vocabulary =
  **0 lines** — the §6 claim "battery UNTOUCHED — zero mode/leg/vocabulary rows move" is true.
  ARCHITECTURE.md measures 690 l at head == its stamp; the run (L) row is IN-LINE, zero
  line-delta. `ui_test.sh` header claims "A–L", tail echo names (L); gate A–L rc=0 and
  battery rc=0 are banked and tail-verified in `out/logs/` (`UI_TEST_RC=0`,
  `BATTERY_RC=0`, `VERIFY_EXIT=0`).
- **Doc-path cite note (non-blocking).** Run (L) cites `.audits/…/out/frames/red/` — uncommitted
  now, but ARCHITECTURE.md cited `.audits` paths 3× at parent (precedent), LEDGER 122×, and
  11 commits across branches have banked `.audits` content; the commit message itself names
  "run artifacts banked by the closing session". MERGE-TIME OBLIGATION for the closing
  session: bank the frames/red + frames/green evidence (or restamp the row); not a FIX here.

## 2. Hygiene — measured, PASS

| File | Δ | Ceiling | Status |
|---|---|---|---|
| `skeleton/ci/ui_test.sh` | 471→**523** (wc at head; delta +52 matches header) | 400 hard, header reason owed | header line 2 restamped IN THE COMMIT, accurate to the wc and the leg (MC 11431 R1 one-gate-script-one-concern ruling re-used) |
| `skeleton/world/WorldDirector.Ui.cs` | 213→**225** | 250 soft / 400 hard | under soft — no header owed ✓ |
| `skeleton/tests/ui/HudQuestAct3CaptureTest.cs` | new **133** | 600 (test) | far under ✓ (`.uid` committed with the file, csproj row at ItemGroup END per S2 precedent ✓) |
| `docs/ARCHITECTURE.md` | **690** (zero line-delta) | states its one-file reason at the top (MC 10255) | exempt by its own stated reason ✓ |
| `LEDGER.md` | 1321 (+1) | one-ledger convention, append-only | grew by exactly the card's row ✓ |

Is `ui_test.sh` at 523 one concern or several? **One, and the ceiling is EARNED**: all twelve
legs A–L are HUD-paint assertions; leg L is structurally identical to legs I/K (two raw
capture runs + marker greps + pixel bars riding the EXISTING `QUEST_CROP` — no new runner,
no battery leg, no mode). The one-concern ruling is pre-existing (MC 11431 R1, stamped at 471).
This is a gate/test-harness script below the 600 test ceiling with an accurate in-file reason —
it is NOT the file MC 11309 exists to split (that is `Bus.cs` at 685 l, §6.6 named split into
`Bus.{FA,FB}.cs`). NOT normalized silently: watch-line — the NEXT card that grows
`ui_test.sh` again (≈>550) owes either a measured header re-justification or the battery-style
section split, so this ceiling does not become a ratchet.

## 3. Layout v2 — PASS, with named siblings

- **This run's artifacts**: all inside `.audits/20261031-2045-questact3/out/` ✓ — verdicts
  (BUILD/TEST/DA), `EVIDENCE.md`, `verify-11311.sh`, `frames/{red,green,test-green-repro}`,
  `logs/`, the save before/after `.sha256` pair, and scratch under `out/.tmp/`. No stray file
  at the project root, no seat-named dir.
- **`out/.tmp/test11311/` (545 MB)**: three full engine worktree builds
  (`wt-batt` 171M, `wt-mutant` 169M, `wt-fixed` 169M) + isolated HOMEs (~35M) + probe source +
  logs. Correctly PLACED (scratch in `.tmp/`), but **DELETE at close** — all reproducible on
  the pinned engine. **KEEP as evidence**: `out/frames/{red,green}` (the RED/GREEN bank the
  §6 row and both verdicts cite), `out/logs/*` incl. `test-probe-and-mutant-markers.txt`
  (cited by TEST-verdict Q4), `real-save-{before,after}.sha256` (savegate proof), and
  `real-savegame.json.bak` until close (then delete — the sha pair IS the durable
  byte-identical proof; the live owner save is untouched). `.tmp/judged/*` lives until the
  JUDGED line below lands.
- **Stray siblings — `/home/claudecode/Games/la-work/11311` (this worktree)**: registered
  git worktree; at MERGE TIME it goes: ff-merge `la/11311` → master (the LEDGER + §6 rows
  already landed in the same commit), then `git worktree remove` + delete the branch. Do NOT
  leave it to join the orphan pile.
- **Pre-existing orphans named (not this run's, MC 11620's scope)**: merged-but-retained
  worktrees `/home/claudecode/la-work/{10103,11587,11654,11717,11717-repro,11733,spot-11587}`
  (all confirmed merged into master via `branch --merged`) and evidence dirs
  `/home/claudecode/Games/la-work/{10103,11587,11654}-evidence`. No new scheme invented:
  MC 11620's sweep owns their retirement; 11311's worktree should ride the same sweep
  immediately at merge rather than waiting for it.

## Card-symptom restatement ruling

The correction (symptom "stale act-two line" is product-unreachable; the real pre-fix face is
`Quest: none`) is named in the commit body, the LEDGER row (READING NAMED clause), ARCH §6
run (L), and both independent verdicts — that is sufficient for the close: the bound truth
carriers now tell the true story, and the board card's fix genuinely closes the true gap.
A one-line `mc-job append` on MC 11311 by the closing orchestrator is worth doing so the
card's own trail carries the correction too, but it is bookkeeping hygiene and **does not
block the close**.

## What I tried to refute and could not

Precedence order, read-side-only claim, the "Quest: none" pre-fix face, the pinned string
against the table, battery zero-diff, header/§6 wc stamps against `wc`, gate/battery/verify
tails, `.uid`+csproj placement, worktree/merge state — every check held. Unchecked (out of
scope per brief): battery re-run, engine rebuild, full module inventory re-derivation — the
two independent verification gates already cover the runtime claims.

# JUDGED: e45ccf2a870af1673b4948f7780f1c97ed124578213b0a67ba9920e0edacd7c1
# VERDICT: PASS
