# MC 11303 close — leg-J TAB-OPEN stage. Acceptance with an evidence level per row, and an explicit non-claim.
PROBE: git -C /home/claudecode/Games/last-animal branch -r --contains abc1af1290508b422820cde2a8f4cfa22c1f9313 => bryn1/master
PROBE: grep -c "TAB_DIALOGUE_DISJOINT" /home/claudecode/Games/last-animal/skeleton/ci/ui_test.sh => ^[1-9][0-9]*$
PROBE: grep -c "DIALOGUE_OVERLAP" /home/claudecode/Games/last-animal/.audits/20261101-1215-taboverlap/out/DA-verdict.md => ^[1-9][0-9]*$

COMMIT=abc1af1290508b422820cde2a8f4cfa22c1f9313
BASE=4d07bf26ef07fafafd27b77e877220486904427b
EVIDENCE-COMMIT=6a1ca1d (banked verification evidence incl. three composed frames, on bryn1/master)

## What this card delivered, and what it deliberately does NOT claim
Delivered: a TAB-OPEN stage on the existing leg J asserting the dialogue band and the Skills/TAB panel region are disjoint, the `428` comment-only coupling replaced by a reference to `SkillsPanel.Region`, and an honestly re-derived size stamp. Zero product-code delta; the battery file is unchanged.

**NOT claimed: that the player no longer loses dialogue text.** The independent reviewer proved the under-panel overlap this card was written for is unreachable in a shipped build — the `PanelViewport` fallback pins band-left at 440 or more against a panel right edge of 428, so no window width produces the overlap — while the real symptom, the window edge cutting the band's right half off below 1152 px, is still live and was certified `RESULT=PASS` by the run's own control frame. That symptom is carried as **MC 11891** under the owner's ruling of 2026-11-03, verbatim `B` (reflow the band to fit; no minimum window size). Closing this card without claiming its symptom is fixed is the point of writing this paragraph.

## Acceptance rows
| Row | Level | Evidence |
|---|---|---|
| TAB-OPEN stage rides existing leg J, no parallel mechanism | VERIFIED | `TAB_DIALOGUE_DISJOINT` / `FAIL TAB_DIALOGUE_OVERLAP` markers exist in the extended leg; the reviewer grep-confirmed no second overlap mechanism and no new file |
| Assertion is not a tautology | VERIFIED by the reviewer's own run | widening `SkillsPanel.RegionWidth` 420 to 450 in a scratch copy took the STOCK headless leg J1 red by name, no env override and no edited assertion — so a realistic future edit trips it |
| RED at an overlapping width | TESTED, with the limitation named | the width-axis red exists only with the fallback dropped (card allowed this reading: "plant a narrow window ... else name the guard chosen"); the guard chosen is named in the commit, LEDGER and architecture doc. The reviewer also corrected the builder's RED narrative: in headless the fallback-dropped plant escapes to top-left so the TAB assert stays green — the TAB-attributed red is windowed-and-planted |
| The 428 coupling is no longer comment-only | PARTIALLY — P3 carried | three comment sites fixed and derived; but the claim that no bare literal survived is FALSE: `ui_test.sh:140` still carries `x 8..428` and `PANEL_CROP` hard-codes `420x200+8+440`. Named in MC 11891 row 4 |
| SIZE stamp honest | VERIFIED by me | `wc -l` at the head = 538, matching the header claim; +15 net comment-only lines; ceiling re-justified in the header rather than silently ratcheted, though the reviewer notes the justification chain is now 4 deep with the 600 hard ceiling about two cards away — the leg split is scheduled in MC 11891 row 5 |
| Nothing regresses | TESTED, two independent full runs | builder's own A-L rc 0 with `0 GATE FAIL`; tester's own fresh-clone run, full A-L rc 0 captured from the process, battery diff 0 lines, engine verified against `engine/PIN.txt`, owner save byte-identical |
| EVIDENCE VERIFY_EXIT=0 | VERIFIED in-repo | the run's `EVIDENCE.md` ends in the literal line from the gate process and is now committed at 6a1ca1d so the verifier can read it |

## My own checks this session, as the closing seat
Rebase integrity: author and committer both `code (11303) <code@agent-town.local>` at the graded sha (an identity slip during the rebase was disclosed by the child and corrected; final state verified). Ancestry: `git merge-base --is-ancestor bryn1/master la/11303` passes, and the fast-forward landed `4d07bf2..abc1af1`, containment re-checked with `git branch -r --contains` rather than a sha equality. Battery diff at the new parent measured 0 lines. `wc -l` re-derived at 538. Banking commit contains 7 files and zero scratch or engine paths.

**Not done by me, labelled:** I did not re-execute the A-L suite myself this close. Three independent runs exist (builder, tester, reviewer's plant legs) and knut's sealed re-run executes the project gate independently; I am labelling my own non-execution rather than implying I ran it.

## Law compliance
Owner's `user://savegame.json` byte-identical (`fdd1cc43a512…`) across every save-touching run under the savegate mutex with isolated HOME/XDG. Pinned mono engine `4.7.2.stable.mono.official.ed1daf0bf` matches `engine/PIN.txt`. No `git config`, no `git add -A`, no `rm -rf` near tracked files. The untracked engine symlink was never staged. Other live trees untouched.

## Follow-ups named, not absorbed
**P1 → MC 11891** the live window-edge clipping plus the false green on it, under owner ruling `B`. **P3 → MC 11891 rows 4-5** surviving hard-coded geometry and the `ui_test.sh` split. **P3 → MC 11892** commit identity enforced at close rather than by instruction, this repo having slipped twice. **P4** the stale `x 8..428` crop comment noted by the tester.

RUNTIME_INTEGRATION/UI gate rc captured from the process by the builder and re-run independently by the tester at the graded sha; both 0.
VERIFY_EXIT=0
