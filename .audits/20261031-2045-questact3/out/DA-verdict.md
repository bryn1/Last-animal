# DA-verdict — MC 11311 phase 4 (act-three quest tracker union)

Build under gate: `f31b4f474b08a4c9f205f346860f2ce439bd2b79` on `la/11311`, parent `eeeacc9`.
DA re-checks this session: diff read in full; state machine read (`QuestLog.cs`, `ActChainSync.cs`,
`WorldDirector.Story.cs`, `WorldDirector.Story.Act3.cs`, `Hud.cs` refresh path); banked RED/GREEN
logs + crops inspected BY EYE; gate/battery log tails and counts re-measured; engine binary
`--version` = `4.7.2.stable.mono.official.ed1daf0bf` == PIN.txt; `master` == `origin/master` ==
`eeeacc9` (branch-only, no push — VERIFIED); battery file `git diff` base..head = 0 lines (VERIFIED);
`wc -l`: Ui.cs 225, ui_test.sh 523, test 133, ARCHITECTURE 690 (all match the stamps); savegate
lock now held by a LATER acquisition (`holder-test-11311.txt` — the test phase, not a ghost);
owner save `fdd1cc43a512…` byte-identical in both banked sha256 files.

## 1. The corrected premise — RULING: same defect, wrong symptom wording; fix is NOT smaller

The card's symptom ("player at act three sees a stale act-two line") is UNREACHABLE, and the
builder's correction is right on the code, which I traced independently:
- Event edge (`WorldDirector.Story.cs:173-176`): `OpenActThree` fires only under
  `_act2Opened && _questsAct2.IsArcComplete` — act two's `ActiveQuestId` is null there.
- Restore arms (`ActChainSync.Run`): `FreshOpen`/`SilentReStart` both require
  `prevAct.IsArcComplete`; `Rollback` fires when restored act two is not complete (and act three
  is then closed); `Adopt` requires act-three rows IN THE SAVE.
- Adopt-then-live-act2 would need a save carrying act-three rows AND a mid-arc act-two log. Act-3
  rows enter a save only after an act-3 open (which implies act-two complete at write time), and
  act-two rows can only regain `Active` via `FromSaveRows` — a load — whose act-3 sync (ordered
  AFTER act-2 sync, `QuestRestoreRows`) rolls act three back whenever restored act two is not
  complete. Induction: no product-written save ever carries both. VERIFIED by code inspection.
So the real pre-fix face is the exhausted fallthrough `Quest: none` — exactly what the RED crop
paints. The card's DEFECT ("act-three quest rows NEVER paint", the MC 11295 F1 gap) is the defect
fixed, in full: the act-three rows now paint. This is the same defect with a mis-described symptom,
NOT a smaller different fix. The reinterpretation was not quiet: it is named in the commit
message, EVIDENCE ("The reading used"), the LEDGER row (READING NAMED) and the ARCHITECTURE §6
clause. Acceptance should be (and is) carried closed with that reading stated — the acceptance
lines themselves (before/after frames, union fix, battery green, VERIFY_EXIT=0) are met literally
under the corrected reading. No restatement gate owed beyond what EVIDENCE.md already carries.

## 2. One idiom — RULING: existing ternary extended in place; no parallel mechanism

`LiveQuestLine()` is the ONLY tracker-line producer (`Hud` binds it live per-frame, no cache,
`Hud.cs:361`); the diff replaces the 2-log ternary with a 3-log ternary in the SAME method, reusing
`FormatQuestLine`; zero new fields/signals/save fields (VERIFIED from diff + battery zero-diff).
`_quests` keeps the act-one identity — the fallthrough leg is untouched and the Quests case-5
proof (battery) re-ran green. Stale-claim sweep: `both act logs`/`unions ONLY` = 0 live hits
(only the append-only LEDGER history rows of 11295, which are history).
Precedence comment truthfulness: the "act three over act two" half is a tie-break for the
double-live state that per §1 is product-unreachable — so it is TRUE of everything that ships
(in every reachable state the newest log with a live row IS the only one with a live row) and its
tie-break role is vacuous. Informational, not a defect (see P4-2).

## 3. The proof's weakest link — RULING: the leg discriminates; no false-green leg found

- Mutation test (analytical): delete the act3 leg → act run asserts `line != "Quest: none"` &&
  `line.Contains(act3Title)` && `act3Active != null` → FAIL. Banked RED IS this mutation run: the
  new test against the unfixed union, marker `LA_QUESTLINE_ACT3: FAIL — line=[Quest: none]
  act3Active=q_h_arrival live=True`, engine rebuilt between halves (build-unfixed.log 20:11,
  build-fixed.log 20:14). I looked at the crops: red paints **Quest: none**, green paints
  **Quest: The Hollow — Reach hollow**. The tiny files are uniform-backdrop crops, legible.
- Baseline control: both sides PASS and the two base PNGs are **byte-identical** across the two
  builds (`fe602c4f…`) — the boot face is a stable control, not a coincidence.
- Opposite mutation (act3 leg leaking at boot) → baseline `!line.Contains(act3Title)` +
  `act3Active == null` → RED. Act2 leg dropped → shipped leg I → RED (re-ran green at this head).
- P4-1: the GATE's leg-L grep accepts any `LA_QUESTLINE_ACT3: PASS` marker (detail text unpinned
  in ui_test.sh); the strength lives in the C# assert and in `verify-11311.sh`, which greps the
  FULL semantic line. Idiom-inherited from leg I; noted, not FIX-worthy.
- P4-2: swapping the act3/act2 ternary legs stays green — vacuous ordering only because the tie
  state is unreachable (§1). If any future save format ever makes it reachable, this is the leg
  that would then need a pin.

## 4. States the capture pair does not cover — none reaches P1

| state | covered? | risk under this diff |
|---|---|---|
| act-two open mid-arc | leg I, re-ran green at this head | none — act3 leg null there, behavior identical |
| post-full-arc "none" | not frame-banked | unchanged: all three `ActiveQuestId` null → same `FormatQuestLine(null)` fallthrough — P3 |
| act-3 open while act-2 has a live row | unreachable by product writes (§1); hand-edited save only | new code paints act 3 (`Adopt`), no crash (`FormatQuestLine` guards unknown ids) — P4 |
| save loaded mid-act-two | shipped restore-sync law + leg history | act-3 sync Rollback → tracker keeps act 2 — unchanged — P3 |
| save loaded mid-act-THREE (Adopt arm) | not frame-banked | tracker flips "none"→act-3 row = the fix, same union read path; capture banks the FreshOpen arm only — P3 |
| live boss-kill event-edge open of act 3 | not frame-banked on the tracker | same reachable paint state as the captured FreshOpen; the ordering half is MC 11295's quest_mono ground; builder names this limitation — P3 |
No uncovered state can paint a WRONG row: every state the diff changes is one where it paints the
act-3 row where "none" was painted before — the intended fix.

## 5. Ghost audit — RULING: no false credit; provenance acceptable, one sub-claim UNVERIFIED-by-DA

- LEDGER row + ARCHITECTURE §6/length-note rows: every re-measurable claim matches (sizes, 49
  run_mode counted myself, MODE_SETS=41 / PAIRING 36==36 / census 2/2 / 0 `GATE FAIL` / tails /
  rc lines in the banked logs; battery ran on `project=…/la-work/11311/skeleton` at the pinned mono
  binary). csproj ItemGroup-END row + engine-minted `.uid` committed — present.
- **MC 11295 provenance**: the F1 gap text survives VERBATIM in the repo's own LEDGER:1307
  (11295's own row: "NAMED OUT-OF-SCOPE FINDINGS: (1) LiveQuestLine (Ui.cs) unions ONLY act1+act2
  — act-three rows never paint … a card should own the act-three union leg + capture pin"). The
  destroyed `/home/svarkor` §6 file therefore weakens nothing load-bearing: the claim that the gap
  was NAMED for this card is repo-local and VERIFIED by me, authored by 11295, not by this card.
  The EVIDENCE itself flags the loss and the re-derivation — honest. The narrower sub-claim "the
  MC 11295 BOARD CARD carries F1 verbatim" I could not fetch (board access is the orchestrator's
  by fleet law) — UNVERIFIED by DA, immaterial given the LEDGER corroboration.
- **MC 10138 limitation**: not claimed retired anywhere; the comment keeps the constraint
  ("_quests keeps its shipped act-one identity") and the code honors it. No contradiction.
- "lock gone" in BUILD-result vs the lock existing now: later acquisition by the test phase — not
  a ghost.

## 6. Disposition for close evidence (MC 11784 honesty)

EVIDENCE.md as written is acceptable to close with, provided these labels are carried into the
close row:
- VERIFIED-this-session (DA): crops' painted text; RED/GREEN markers in banked logs; log tails +
  rc + counts re-measured; battery zero-diff; no push; owner save byte-identical; engine pin;
  LEDGER:1307 provenance quote; file sizes vs stamps.
- TESTED (banked, at-head, builder-run): full ui_test A–L and full battery — I audited the logs;
  a DA cold re-run was NOT possible (the savegate lock is held by the concurrent test phase and
  the law forbids touching a foreign holder) — knut/reviewer re-run from cron covers this
  independently.
- INFERRED (say so in the close row): (i) worktree contents at the 20:18/20:58 gate runs were
  byte-identical to the 21:01 commit; (ii) the savegate hold/release lifecycle itself (corroborated
  by isolated-HOME use + byte-identical owner save); (iii) the live boss-kill event-edge tracker
  face equals the banked FreshOpen face (same union read path); (iv) the MC 11295 board card
  carries F1 verbatim (repo LEDGER copy VERIFIED).
- The premise restatement stays attached: "stale act-two line" → exhausted fallthrough
  `Quest: none`; the defect (act-three rows never paint) is unchanged and closed.

## Findings register
- P3-1: mid-act-3 save-load (Adopt arm) and post-full-arc "none" tracker faces are not frame-banked (behavior unchanged or fix-intended; same union read path).
- P3-2: live boss-kill act-3-open tracker face not frame-banked (builder-named limitation; MC 11295 owns the ordering).
- P4-1: gate leg L greps the PASS marker without pinning its detail text (verify script pins it; leg-I idiom inherited).
- P4-2: ternary precedence is untested-by-design — its tie state is product-unreachable; re-pin if saves ever make double-live rows reachable.
- P4-3: expected title derived from `Table.Entries[0].Title` rather than a literal (follows table edits; same idiom as parent legs; `verify-11311.sh` pins the literal line as backstop).
No P0/P1. No false-green, no second mechanism, no ghost credit found.

# JUDGED: f37bb2b3c70392c51acfb901a2f3307e027c80b172ed4d6242e6437244dd3e08
# VERDICT: SHIP
