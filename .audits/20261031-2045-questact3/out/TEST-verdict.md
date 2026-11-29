# TEST-verdict — MC 11311 (test profile, 2026-10-31) — graded by RUNNING

Build under test: `f31b4f474b08a4c9f205f346860f2ce439bd2b79` on `la/11311`
(worktree `/home/claudecode/Games/la-work/11311`, parent `eeeacc9…`). Pinned mono
engine used for every run: `4.7.2.stable.mono.official.ed1daf0bf` == `engine/PIN.txt`
(measured `--version` this session). SAVEGATE `/tmp/la-savegate.lock` acquired
(holder-test-11311, long-lived lease), identity-checked release, lock gone; every
save-touching run under isolated HOME/XDG — owner's real `savegame.json` sha256
`fdd1cc43a512…` byte-identical at session end. Scratch rig under `out/.tmp/test11311/`
(three scratch trees, never the product repo; master untouched, no push, babayaga untouched).

mutation: manual only — C# project, no mutmut/stryker runner exists for it; the mechanical
equivalent (revert-the-leg + run) was DONE for the one leg this card owns (Q1 below).

## Q1 — does the capture test reach the real LiveQuestLine, and would it survive the union leg removed?
**It reaches the real implementation; REMOVAL WAS RUN, not reasoned.** Scratch copy of the
worktree with ONLY `WorldDirector.Ui.cs` reverted to the parent (`git show HEAD^` — act-three
leg absent, diff-verified); new test + gate leg KEPT; engine import/build rc=0 both trees.
- `out/verify-11311.sh` on the MUTANT: **VERIFY_EXIT=1**, marker
  `LA_QUESTLINE_ACT3: FAIL — line=[Quest: none] act3Active=q_h_arrival live=True`, baseline
  control still PASS (leg discriminates, not vacuous red). (`logs/test-verify-mutant.log`)
- FULL shipped gate `ci/ui_test.sh` A–**L** on the MUTANT: rc=**1** — A–K green, red exactly at
  `run L: act-three self-check marker missing … F1 gap is back` (`logs/test-ui-AL-mutant.log`).
- Same rig on the FIXED scratch tree: VERIFY_EXIT=**0**, act-three marker
  `PASS — line=[Quest: The Hollow — Reach hollow] act3Active=q_h_arrival live=True`, and my
  capture `frames/test-green-repro/la-ql3-act3.png` is **byte-identical** to the builder's banked
  green (`sha256 73914f12aba7e01a…` both). Mutant quest-row stddev `0.162728`/diff `0.265545`
  == the builder's banked RED frames EXACTLY (independent reproduction of their red half).
Test reaches the real path: HUD `QuestGauge` is bound to the director's `LiveQuestLine`
(`WorldDirector.Ui.cs:73 BindLive(…, LiveQuestLine)`), act opens through the REAL save path
(`FromSaveRows` + `SaveGame/LoadGame`, shipped FreshOpen arm), and the marker asserts
HUD == `LiveQuestLine()` (no-cache law). Verdict: **not false-green — it goes RED on the planted fault.**

## Q2 — do the banked RED/GREEN frames actually differ in the quest row?
VERIFIED by this tester, two ways: (a) re-cropped both banked full frames at the leg-I crop
`500x26+72+182` and READ the pixels: RED paints **`Quest: none`**, GREEN paints
**`Quest: The Hollow — Reach hollow`**; (b) recomputed the bars independently from the banked
PNGs: red row stddev 0.163 / base-vs-act diff 0.266·0.111; green 0.261 / 0.283·0.134 — bars met.

## Q3 — full battery: MY run, not their log
`ci/runtime_integration_test.sh` on a scratch tree, pinned engine, isolated HOME, savegate held:
rc=**0**, 21,213 lines, `RUNTIME_INTEGRATION_TEST: mode=` count **49**, `GATE FAIL` count **0**,
tail `RUNTIME_INTEGRATION_TEST: GATE PASS — authoritative runtime path verified …`,
`FALL_RECOVERED_CENSUS 2/2 OK`, `MODE_SETS_CHECK: GREEN … (RuntimeIntegrationProof=41, …)`
(no mode added), `PAIRING OK — 36 stage bodies == 36 entry arms`. Raw transcript banked:
`logs/test-battery-raw.log` (starts 21:20:31Z, ends rc=0 22:02:19Z). Full ui gate A–L on the
fixed tree too: rc=0, 0 GATE FAIL (`logs/test-ui-AL-fixed.log`). **Battery zero-diff verified**
(`git diff HEAD^ -- skeleton/ci/runtime_integration_test.sh` empty; count 49=38+11 unchanged).

## Q4 — negative/boundary side of the precedence rule (my own probe, `logs/test-probe-and-mutant-markers.txt`)
Scratch SceneTree probe (5 modes, same boot idiom, fixed tree; `LA_T11311_PROBE`):
- `act2open` (act1 exhausted, act2 row Active): paints act2 row `Quest: The Way Down — Reach ruins` ✓
- `none` (both earlier logs exhausted, act three never opened): paints `Quest: none` ✓ — the
  fallthrough is NOT regressed by the new leg.
- `precedence` (SYNTHETIC overlap — act2 Active AND act3 Active together via `FromSaveRows`
  direct-set, a state play cannot reach; EVIDENCE names why): paints **act three**
  `Quest: The Hollow — Reach hollow` while `a2=q_r_descent` is still Active → act3 > act2 holds.
- `identity` (the shipped FreshOpen drive): act3 row paints AND `Quests.Status("q_boss") ==
  Completed` reads through `_quests`, `_quests.Table` holds `q_intro`, NOT `q_h_arrival` →
  **`_quests` keeps its shipped act-one identity** (MC 10138 constraint kept; no reference swap
  — diff shows none and the runtime read-back agrees).
- `boot`: act-one boot face (`Answer in Tongue`, q_speak Active) unchanged — the union's act-one
  leg owns the tracker at boot as shipped. (First boot run FAILED — tester's probe pinned the
  table's FIRST title, not the ACTIVE row's; the printed line already proved the product right;
  probe fixed, re-run PASS. My probe is itself RED-capable, proven by its own first false-RED.)
The leg-L gate leg's own RED-firing was seen through the REAL transport twice (verify script +
full shipped gate), not only the builder's planted half.

## Q5 — hygiene + dead code
wc: `WorldDirector.Ui.cs` 225 (<400, no header owed), `ui_test.sh` **523** with the >400 SIZE
reason line RE-STAMPED line-2 carrying the MC 11311 clause ✓, new test 133 (≤600) ✓.
`dead_code.py skeleton --live skeleton/world --lib src --lib tests/ui --no-fns`: 36/36 lib
modules reached (the new capture script is wired by its csproj row — counted); 3 DRIVERLESS
findings are all PRE-EXISTING untouched by this diff (filed to the run's hygiene batch, NOT this
card's defect, NOT deleted here): `ci/bridge_mvp_test.sh`, `ci/determinism_cmp.sh`,
`ci/sky_real_mount_probe.sh`. No TODOs in the diff; docs rows (LEDGER + ARCHITECTURE §6) landed
in the same commit and name the leg.

## Readings that differ from the builder's — none material
The card's "stale act-two line" wording is unreachable (named in EVIDENCE §reading); the banked
RED is the exhausted fallthrough `Quest: none` — this tester reproduced EXACTLY that face on the
mutant, so the banked RED is the product's true before-face. Test-quality note: the pixel bar is
NOT a discriminator (the mutant's `Quest: none` row passes the stddev/color bars); the pin is the
semantic marker line + the title grep — correctly ordered in both the test and the gate.

## Findings (classified, none block)
- P4 (evidence hygiene): builder's `out/logs/battery-full.log` (4173 l) is a filtered battery
  save — `run_mode` echoes full engine stdout (raw at this head 21,213 l, `logs/test-battery-raw.log`).
  The gate ran; the banked log is not its raw output. EVIDENCE quotes match my raw run's markers.
- P4 (pre-existing dead code): the three DRIVERLESS `ci/*.sh` above (batched hygiene card).

Acceptance rows (`before/after frames + union fix at existing idiom + full battery green + EVIDENCE VERIFY_EXIT=0`):
1. before/after frames — TESTED (recomputed + seen + mutant reproduces red exactly)
2. union fix at existing idiom — VERIFIED (diff read: one ternary leg extended, precedence comment;
   `_quests` identity runtime-checked)
3. full battery green — VERIFIED (this session's own rc=0 run, 49 modes, 0 GATE FAIL)
4. EVIDENCE VERIFY_EXIT=0 — VERIFIED (script exists, re-runnable, and reproduces green here on the
   fixed tree / red on the planted mutant)

# JUDGED: e45ccf2a870af1673b4948f7780f1c97ed124578213b0a67ba9920e0edacd7c1
# VERDICT: PASS
