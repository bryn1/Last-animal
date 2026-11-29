# DA-c2 scratch — MC 10420 re-gate @ 6f33cd4 (checkpoint)

- head==master==6f33cd4 VERIFIED (git rev-parse both).
- Clamp closure: CompanionFollowBody.cs:166 `if (GroundClamp != null) want = GroundClamp(want);` before lerp :169; delegate = method ref to WorldDirector.ClampToGround (Ground.cs:90, XZ-only :73-74, disarmed=identity+loud PushWarning :64-71). NO second clamp arithmetic in body (no Mathf/Min/Max in file). Lerp convex → clamped target + convex box ⇒ position inside.
- Construction sites: exactly 3 `new CompanionFollowBody` (Roster.Wild.cs:105, Roster.cs:255, :295); WireFollowClamp at all 3 (:126/:263/:303). Target setters exactly the same 3 bodies (Roster.Wild.cs:84, Roster.cs:258/:298). Zero .tscn/.cfg instantiation (grep exit 1) ⇒ no constructor bypass.
- Recruit seam (TryRecruitOfferedWild): no position write (flags/Name/list moves only).
- Position-writer re-sweep at head: 14 writers triaged — follower: only the clamped lerp; EnemyActor belt (cycle-1 covered); FollowCamera (camera); Motion.cs leg/arm LOCAL Position (visual); Roster.Wild.cs:121 clamped; WorldDirector.cs:197/:247/:395 PLAYER only, unclamped by design (file untouched by diff).
- Sweep: SweepInside 3rd loop over `_director.FollowerBodies` (GroundClamp.cs:318) == real surface Roster.cs:65 (`IReadOnlyList => _bodies`). FOLLOWER_OUTSIDE_EXTENT fail line :325.
- Cycle-1 byte-keep: deletions in GroundClamp.cs = doc-comment lines + `case 3: GFinish()` relabel + PASS-echo text only. Battery: FR_CENSUS=1 unchanged (:653); zero-FR in-leg grep kept; NO exact-count assert on sweep (substring grep). mode-sets GREEN 30 / PAIRING 26==26 in log.
- Non-vacuity: groundclamp-plantred.log:64 `FOLLOWER_OUTSIDE_EXTENT Companion21 at (48.073,2.77,0) beyond ground x[-48..48] … (recruit-hover)`; plant-red-exit.txt PLANT_EXIT=1; plant log shows RECRUITED (line 61) so it died INSIDE the F-DA1 case; no FOLLOWER_EDGEHOVER in plant log. Restore pair: green-3.log lines 65/67/128/129 byte-carry the same assertions; verify-logs.sh §1 byte-compares green-2 vs green-3.
- MY RUNS: grep audit above + `bash verify-logs.sh` → VERIFY_EXIT=0 (this session). Battery logs: 0 GATE FAIL, tail GATE PASS carries c2 text, census 1/1, EDGEHOVER/PLAYER_UNCLAMPED at :3067/:3069. 4×GATE PASS echo = pre-existing intermediate echoes (script lines 284/293/392) — not stale, not a dup mechanism.
- Plant residue: `false &&`/`PLANT-RED` grep head tree exit 1 (clean).
- P4 nits (non-blocking): (a) body docstring "Null only in a disarmed scene" mis-attributes — WireFollowClamp is UNGATED, delegate non-null even disarmed; disarm identity+warning comes from ClampToGround itself (method's own comment is correct). (b) groundclamp-green-1.log named "green" but is the documented pre-import RED run.
- Engine NOT run (task forbids); runtime claims ride retained logs + the re-runnable verify-logs.sh I executed.

# F-DA1: CLOSED — cannot break it. Verdict SHIP.
