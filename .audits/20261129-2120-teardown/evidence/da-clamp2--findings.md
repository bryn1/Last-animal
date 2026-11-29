# DA findings — MC 10026.29 f640a87 (ground-extent MOTION clamp) — card 10420
Start: 2026-10-12 07:48:47 UTC. Hard deadline 09:03 UTC; STOP analyzing 08:43 (min 55).
Priors read: TEST PASS (6/6, two plant-reds), ARCH FAIL-on-docs-only (F-A..F-E known-open, NOT re-reported), mechanism single-source certified by ARCH — my override mandate: find a code path contradicting that.

## Checkpoints
(t0) priors read; commit stat = 15 files +584/-87; new files WorldDirector.Ground.cs (162), GroundClamp proof (201).

## S1 MOTION coverage — RESULT: FIX (headline)
PROBE: grep all `GlobalPosition|Translate|Position =` writers over world/ + src/ (14 hits, all triaged);
grep respawn/knockback/impulse/save-restore (zero enemy-position save/restore writers; SaveLoadController
persists PLAYER position only, :165-221); SetGroundBounds/ClampToGround call-site census.
- Enemy motion: plan clamp EnemyActor.cs:97-103 + body belt :130-136 — covered. Spawn Configure
  (EnemyActor.cs:55 x,4,z) not itself clamped; belt catches tick-1; ring 2-4m inside ground — survived.
- Respawn: none exists (comment WorldDirector.cs:234 "no kill-plane, no respawn"). Knockback: none
  (RULING-1, ActorVisual.cs:18 "no physics impulse"). Save-restore: enemies/wilds NOT persisted — no writer.
- ⚠ HEADLINE FIX: CompanionFollowBody._Process CompanionFollowBody.cs:148
  `GlobalPosition = GlobalPosition.Lerp(want, t)` — want = Target.GlobalPosition ± FollowDistance(3.5)
  with NO ground_extent read, NO injected bounds (class is Node3D, Y frozen :144 `want.Y = Y`, gravity-less).
  The leash is set on the REAL production recruit path: WorldDirector.Roster.Wild.cs:82
  `wild.Target = Player` (TryRecruitOfferedWild, pay_wage press). Player is intentionally unclamped →
  player hovers at x=46..47.9 → recruited companion converges to player+3.5 → x up to ~51.4, ~3 m past
  the 48 m edge, standing ON AIR, and it LURES the player off-edge (the exact fall-lure class of the
  original x=66.69 pair; MC 10404 rescue catches the player, so census stays 1/1 — invisible to CI).
  This CONTRADICTS ARCH check-3 row "Target stays null... placement-clamping is complete for them":
  null at spawn, set on recruit. ARCH's single-SOURCE (one meta channel) half survives; its
  completeness half does not. Commit title "enemy motion + co-locations end at the loaded ground" is
  literally true (companions are neither) but the one-clamp guarantee does not cover the ONE live
  follow-MOTION path in the game. Pre-existing (MC 3943 2g era) — not a regression; fixer = route the
  follow target through the SAME ClampToGround (inject bounds per the EnemyActor.SetGroundBounds precedent).

## S2 extent semantics — RESULT: SURVIVED
PROBE: terrain_builder.gd:67 vs CollectGround (WorldDirector.Ground.cs:144-156) math line-by-line;
build_collision :97-100 overshoot comment + mw formula; rebuild-caller grep (zero callers outside _ready);
zone scene refs (zones/{meadow,canyon,ruins}.tscn — script attach only, no runtime loader found).
- Full-metres vs half: publisher full m, reader halves (c ± e*0.5) — consistent; node GlobalPosition
  centering matches the mesh "centred on this node"; leg cross-check meta==TerrainVisual AABB passed (TEST).
- Collider deliberately OVERSHOOTS the meta box by ~1m/side (mw = ceil+2, "skirt"): clamp box (visual edge
  ±48) is strictly INTERIOR to physics floor → pinned actors never stand on the collider lip — conservative
  direction, no edge-jitter class. 
- Republish/rebuild: all build+set_meta happens once in _ready, zero runtime rebuild callers → N/A today;
  a FUTURE rebuild that re-meshes without re-publishing would silently desync — unguarded but no live path.
- Live actors vs re-resolve: EnterZone→ResolveGround BEFORE ApplySpawnSet; TravelToNextZone QueueFrees all
  _zoneEnemies (ClearZoneEnemies, WorldDirector.cs:371-381) before re-fielding → no enemy carries a stale
  injected box across zones. canyon/ruins have no runtime ground loader found → all zones share the meadow
  box at runtime; consistent with shipped shape, disarm-armed per entry either way.
- UNION of disjoint grounds = bounding box incl. air-gaps (Ground.cs:130-135, self-declared "future
  multi-ground scene"): today exactly ONE Ground node per scene → dormant. P4 note, not FIX.

## S3 pin side-effects — RESULT: SURVIVED
PROBE: steady-state trace of EnemyActor._PhysicsProcess at the edge: plan clamp sets Ai.Position=48; body at
48 → dist<=0.02 → vel.X/Z=0 → no outward pressure next tick (no jitter); belt only writes when x/z differ;
plan re-anchor keeps AI state consistent (AI reads its own clamped Position next SetBehavior). Corner:
independent X/Z clamp allows wall-slide along one axis — physically sane. PIN 30-frame hold under flee
pressure VERIFIED non-vacuous by TEST wall (body x=48 plan x=48, both plant-reds exit 1 naming position).
PLAYER: production writes are WorldDirector.cs:197 (save-restore), :247/:395 (rescue/travel to _spawnOrigin)
— NONE pass through ClampToGround (grep ClampToGround callers: Roster.Wild:119 wild body, CalmingSpeak:224
+ GroundClamp:84/:125 proof-leg teleport choreography). Production player never pinned; proof-leg clamping
of the leg's own +60m teleport is the intentional DoD-2 change (zero in-leg FALL_RECOVERED), leg subject
(calm+speak state machine) unaffected, calm_use still green.

## S4 census masking — RESULT: SURVIVED
PROBE: read runtime_integration_test.sh:600-655 (in-leg zero-FR greps for GROUND_CLAMP + calm_use;
FR_CENSUS=1 EXACT-count tail with documented red-pair "planted extra echo takes 1->2, exit 1").
FALL_RECOVERED is Y-based, PLAYER-only (WorldDirector.cs:241-247, logic byte-identical pre/post commit —
diff shows comment-only change); clamp is XZ-only and never touches player production motion → no new
fall class can be hidden by the clamp; own-leg (40,-30,40) still fires (TEST wall census 1/1). The calm
pair was retired by REMOVING the fall cause (co-locations clamp), not by suppressing the marker.
Residual: the clamp leg's choreography never recruits a wild → the follower drift path (S1) is invisible
to the sweep AND to the census (followers are gravity-less Node3D, never produce a FR line). Same finding,
one face only — not double-counted.

## S5 DoD residue — RESULT: SURVIVED (with S1 cross-ref)
PROBE: git show f640a87 --stat full 15-file list: ZERO .tscn, zero FollowCamera/camera files → no fold rode.
Spawn co-locations: Roster.Wild.cs:119 ClampToGround-wrapped ✓; grep for other body-placement writers
found only Configure spawn-ring (belt-covered, deliberate, comment EnemyActor.cs:127-129) and player
writers (S3-exempt by design). GROUND_CLAMP leg read fully (201 l): pin non-vacuous, AABB cross-check via
Mesh.GetAabb, sweep docstring says "EVERY live enemy + wild body" — literally true (Enemies+WildBodies
lists), which is exactly why the leg stays green: recruited followers live in _bodies/FollowerBodies
(WorldDirector.Roster.cs:52/62), NOT in either swept list → structurally unswept. Feeds S1 headline.

## Provenance (fair-fight check)
git blame: Roster.Wild.cs:82 (Target=Player) = 903b9a6 (MC 10080); CompanionFollowBody.cs:148 (lerp) =
f0662c6 (svarkor) — BOTH predate f640a87 → finding is a PRE-EXISTING gap, not a regression; the commit's
own completeness certification is what makes it this card's business.

## Verdict line: FIX — headline F-DA1 P2 (CompanionFollowBody.cs:148 unclamped follow MOTION, leash at
WorldDirector.Roster.Wild.cs:82, invisible to the leg sweep by list-membership); S2/S3/S4/S5 survive;
docs F-A..F-E not re-reported per task.
