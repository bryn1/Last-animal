# ARCH-c2 checkpoint — measurements (run 2026-10-12, tree = 6f33cd4 master, git status clean)

- HEAD: 6f33cd4da0919169e5df33e8da6a0396a52ee10f, master, porcelain empty (VERIFIED)
- cycle-2 touched (name-status, all M — ZERO new files): LEDGER.md, docs/ARCHITECTURE.md,
  skeleton/ci/runtime_integration_test.sh, ci_proofs/RuntimeIntegrationProof.GroundClamp.cs,
  ci_proofs/RuntimeIntegrationProof.cs, world/CompanionFollowBody.cs, world/WorldDirector.Ground.cs,
  world/WorldDirector.Roster.Wild.cs, world/WorldDirector.Roster.cs
- cycle-2 NEW-touched (not in f640a87 set): CompanionFollowBody.cs, WorldDirector.Roster.cs

## Leg counts (VERIFIED run)
- grep -cE '^run_mode ' ci/runtime_integration_test.sh = 41
- grep -cE '^run_mode [a-zA-Z0-9_]+[[:space:]]+fail' = 10  → pass 31
- battery header :20 "41 run_mode legs = 31 positive modes + 10 negative" ✓
- ARCHITECTURE.md:518 "At this tip: **40 legs = 30 pass + 10 fail**" ✗ STALE (F-B)

## Pairing / modes (VERIFIED run)
- python3 ci/mode_sets_check.py EXIT 0: GREEN, RuntimeIntegrationProof=30; PAIRING OK 26 == 26
- python3 ci/mode_sets_check.py --selftest EXIT 0
- ARCHITECTURE.md:519 "PAIRING OK — 25 stage bodies == 25 entry arms at this tip" ✗ STALE (F-C)
- ARCHITECTURE.md:258 "(24 bodies == 24 arms)" — inside "[SPLIT PAID at 4134d67 …]" historical
  bracket → judged HISTORICAL, not a stale current-truth row (observation only)

## Stage map / NEXT FREE (VERIFIED grep)
- ARCHITECTURE.md:495 "Max allocated NOW = 103; NEXT FREE = 104 (measured: zero case 104 / _stage = 104 in the tree)"
- tree truth: case 104 @ ci_proofs/RuntimeIntegrationProof.cs:563 ; _stage = 104 @ Compose.cs:285
- case/_stage 105 or 106: ZERO hits → real NEXT FREE = 105; doc-suggested 104 is TAKEN → F-A teeth live
- stage table :497–:515, last row "| 103 | ACT_THREE | .Story3.cs |" @:515; grep "| 104 |" = zero → table row missing

## SIZE stamps vs wc -l (VERIFIED wc/awk)
| file | pre-c2 wc / stamp | post-c2 wc | c2 header stamp | match? |
|---|---|---|---|---|
| ci_proofs/RuntimeIntegrationProof.cs | 574 / (557 stale) | 583 | "583 l … wc AT this head" (:1) | ✓ F-D FIXED |
| world/WorldDirector.Roster.Wild.cs | 164 / 158 stale | 171 | "169 l (+5)" (:1) | ✗ 169≠171 (F-E still open) |
| world/WorldDirector.Ground.cs | 162 / 162 true | 179 | "177 l (+15)" (:1) | ✗ 177≠179 NEW stale |
| world/WorldDirector.Roster.cs | 389 / 389 true | 394 | "391 l (+2)" (:1) | ✗ 391≠394 NEW stale |
| world/CompanionFollowBody.cs | 150 / none | 171 | (no SIZE stamp; first-5 = usings/comment) | no claim → no lie |
| ci_proofs/…GroundClamp.cs | 201 / none | 340 | (no in-file SIZE stamp) | ARCH :280 "340 l" ✓ |
| ci/runtime_integration_test.sh | — | 667 | ":2 667 l by wc AT this head" | ✓ (first-5 ✓) |
- Proof.cs header claims: "the 208-l mode doc" = awk '/Modes (env/,/^\/\/ Run:/' = 208 ✓; "the 30-mode dispatch" = check 30 ✓
- mode-doc awk: 201 + 7 (c2) = 208 ✓ vs ARCH :493 "208 l at this tip" ✓
- delta arithmetic class: 164+5=169≠171, 389+2=391≠394, 162+15=177≠179 — commit msg claims
  "Headers restamped to wc AT this head (never delta-sums)" — CONTRADICTED by wc for 3 files

## Other doc rows @ c2 (VERIFIED)
- ARCH :262 "measured 583 l at this head" ✓ ; :292 "(max entry Proof.cs 583, …)" ✓
- csproj <ItemGroup> count = 1 ✓ ; ci_proofs/*.uid = 31 ✓ ; all touched files trailing-0a (wc honest)
- LEDGER.md = 1267 l, LAST line = "MC 10420 / 10026.29 CYCLE 2 — F-DA1 … 2026-10-12 … this commit"
  = HEAD commit; git log -3: 6f33cd4 (10-12) f640a87 (10-12) 575679e (10-11) → not stale ✓
- ARCH file-map rows for new files: none expected (zero new files in c2), none added ✓
- commit msg "stage-map/leg-count/pairing rows (F-A/F-B/F-C) are KNOWN-OPEN, the scheduled docs
  fixer owns them" — declared intent; rows remain false at tip regardless

## Verdict rows still stale (FAIL set)
1. F-A  docs/ARCHITECTURE.md:495 (+ missing table row, table ends :515)
2. F-B  docs/ARCHITECTURE.md:518
3. F-C  docs/ARCHITECTURE.md:519
4. F-E  skeleton/world/WorldDirector.Roster.Wild.cs:1 (claims 169, wc 171)
5. NEW  skeleton/world/WorldDirector.Ground.cs:1 (claims 177, wc 179) + docs/ARCHITECTURE.md:108 ("177 l")
6. NEW  skeleton/world/WorldDirector.Roster.cs:1 (claims 391, wc 394)
RESOLVED: F-D (Proof.cs header fully true @ 583/208/30)
