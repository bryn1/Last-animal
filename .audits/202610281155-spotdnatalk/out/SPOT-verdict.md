# SPOT-VERDICT — MC 11587 v0.6.0 RELEASE CUT (talk-to-creatures increment)

Gate: card 11587 verbatim — *"cut ONLY after SPOT-verdict PASS on tip >= 72d3d0a."*
Tip under gate: `72d3d0a6f6f0b760c0207d61983bd2c8ad281cc9` (= `git ls-remote origin master`, VERIFIED this session; local master == origin/master == tip).
Increment: MC 11493 talk-to-creatures (DNA_TALK leg, stage-111 proof + `world/WorldDirector.Talk.cs`).
Tester: `test` subagent (leaf, MC 11587 brief), 2026-10-28 19:00–20:15 UTC, VM350.
Worktree: `/home/claudecode/la-work/spot-11587` branch `spot/11587` @ 72d3d0a — ZERO commits, ZERO pushes, `git status --porcelain` empty at end (all engine/copy artifacts gitignored or outside the tree). No repo file edited; the planted-bad ran only in the throwaway copy under this out dir.

## Deviations & environment findings (read before the rows)

- **D1 — the brief's engine was the wrong build; restored per the repo's own pin law.** The
  env line `GODOT=/home/claudecode/Games/.tools/godot/Godot_v4.7.2-stable_linux.x86_64` is the
  STANDARD (non-mono) 4.7.2 editor (no mono strings in the ELF; every C# autoload failed
  "No loader found for resource ... .cs", boot_test went rc=1 with zero of our code loaded —
  banked as `leg1-import.log`/`leg1-build.log`/first boot attempt inside `leg2-boot_test.log`
  context). The repo's own rule (`engine/PIN.txt` + `engine/local.sha512` + `toolchain.sh`)
  is the **mono** editor vendored at
  `engine/Godot_v4.7.2-stable_mono_linux_x86_64/Godot_v4.7.2-stable_mono_linux.x86_64`.
  No mono editor existed anywhere on this host (full-fs `find` for `*mono_linux*`: zero hits).
  REMEDY (no new mechanism — repo-documented restore): downloaded the official
  `Godot_v4.7.2-stable_mono_linux_x86_64.zip` from the godotengine 4.7.2-stable release;
  sha512 `1855960b27ee...02d13` == the committed pin in `engine/local.sha512` (`sha512sum -c`: OK);
  unzipped INTO the worktree's gitignored `engine/` dir (zero repo change). Engine then reports
  `4.7.2.stable.mono.official.ed1daf0bf`. All legs below ran on that binary. The orchestrator's
  "already VERIFIED — do not re-derive" env line was CONTRADICTED; re-derivation was mandatory.
- **D2 — worktree collision, external cause, recovered.** At 19:08:29 UTC a concurrent fleet
  session (MC 11605/card 11620, agent-town `session-worktree.sh` prune-test deploy) deleted my
  `/home/claudecode/la-work/spot-11587` tree through a buggy `--apply` fixture that leaked the
  live `~/la-work` root (their own test output names it: `FAIL dry REMOVE set: [.../spot-11587]`,
  /tmp/deployed-test-run.out; their fix "empty=OFF actually disables the extended pass" committed
  ~19:21 UTC). Re-created the worktree at the same path/branch @ same sha at 19:23 UTC; parent
  seat was notified mid-run. Zero data loss (branch survived; nothing had been written there but
  gitignored build dirs).
- **D3 — leg scope.** The DoD names SINGLE legs, not the full 49-leg battery; each leg was
  spawned EXACTLY as the battery's own `run_mode`/`LOGTALK` idiom spawns it (same script,
  timeout, env), not via a wrapper. Battery-green is what the release CI runs; this SPOT gate
  proves the increment + boot + positive + vocabulary legs on the exact tip.

## Environment law compliance

- **SAVEGATE**: lock `/tmp/la-savegate.lock` acquired at intake (FREE — verified by absence,
  mkdir-mutex) with holder file `holder-spot-11587` naming the identity; released at run end
  identity-checked (holder removed only while my file was the holder). No foreign holder ever
  existed during the run; none touched.
- **HOME isolation**: EVERY engine spawn ran with `HOME=<out>/home`
  `XDG_DATA_HOME=<out>/home/.local/share`. Proof of isolation: dotnet/NuGet caches landed under
  `<out>/home`; the shared `~/.local/share/godot/app_userdata/Last Animal/` mtime is
  `2026-10-27 23:33:08` — before session start, unchanged throughout (VERIFIED at end).
- **FRESH-WORKTREE --IMPORT LAW**: honoured — `--import` before any gate; bounded retry ≤3 with
  `.godot` wipe + re-import armed for the known `--build-solutions` quit-segfault class (never
  needed: attempt 1 green on the mono engine).

## DoD rows

| # | What ran | Exact command | rc | Log | Could it stay green while the code is broken? |
|---|---|---|---|---|---|
| 1 | Engine import + C# build in the worktree (mono, hash-verified — D1) | `"$GODOT" --headless --path $WT/skeleton --import` then `"$GODOT" --headless --path $WT/skeleton --build-solutions --quit-after 1` (GODOT = worktree mono editor) | 0 / 0 | `leg1-mono-import.log`, `leg1-mono-build.log` (the vacuous non-mono pair kept as `leg1-import.log`/`leg1-build.log` for the honest trail) | Weak on its own: rc=0 proves compile + import only — the non-mono run showed it CAN stay green with zero C# loaded. That's why the DoD pairs it with legs 2–3, which load and exercise the assembly. Post-build the mono pair proves `LastAnimalPreflight.dll` + GodotSharp exist (checked). |
| 2 | Boot gate + positive runtime chain | `bash skeleton/ci/boot_test.sh`; `LA_GATE_MODE=positive timeout 240 "$GODOT" --headless --path $WT/skeleton --script res://ci_proofs/RuntimeIntegrationProof.cs` | 0 / 0 | `leg2-boot_test.log` (`BOOT_TEST: GATE PASS`), `leg2-positive.log` (`LA_GATE: PASS` + PLAYER_EXISTS_MOVED, ENEMIES_EXIST_TARGETED, DNA_EXTRACTED_EMITTED, HUD_REFLECTS_STATE, COMPANION_FOLLOWS all present) | Real-implementation reach: the proof drives the live main.tscn composition root. Stay-green risk: single leg sees one seed of the run; the negative-control legs (the battery's 11 `fail` arms) are the anti-vacuity machinery and were NOT re-run individually here — mode count 49 + leg-5 prove the machinery is live at this tip. |
| 3 | **THE INCREMENT — DNA_TALK, both battery spawns** | `LA_GATE_MODE=DNA_TALK timeout 240/300 "$GODOT" --headless --path $WT/skeleton --script res://ci_proofs/RuntimeIntegrationProof.cs` (battery lines 300–307 idiom) | 0 / 0 | `leg3-dna_talk-runmode.log`, `leg3-dna_talk-wire.log` | `LA_GATE: PASS` + `DNA_TALK_EXCHANGED` + ALL SIX named wire markers: `TALK REFUSED — dialogue in progress`, `TALK REFUSED — no creature in range`, `TALK REFUSED — no tongue you know`, `TALK REPLIED`, `BANDSTATE node='talk_`, `DNA_TALK_BAND_DISJOINT`. Two independent spawns agreed. Stay-green: closed by leg 5 — the leg is MEASURED to go RED on the named invariant break. (Known fleet fact: an unknown LA_GATE_MODE silently falls back to positive — not a risk here, the DNA_TALK_* markers are leg-specific prints the positive path never emits.) |
| 4 | Mode vocabulary + stage pairing + leg count | `python3 skeleton/ci/mode_sets_check.py --project skeleton` (+ `--selftest` shipped RED-pair); `grep -cE '^run_mode ' skeleton/ci/runtime_integration_test.sh` | 0 / 0 | `leg4-mode_sets_check.log` (`MODE_SETS_CHECK: PAIRING OK — 36 stage bodies == 36 entry arms`), `leg4-mode_sets_check-selftest.log` (planted drift UNPAIRED → RED as expected) | COUNT MEASURED AT THIS TIP: **49** = 38 `pass` + 11 `fail` (awk-split of the expect column) — LEDGER's stale 45/47/48 stamps ignored per brief. The selftest proves the checker itself can fail (fleet law: seen red). Stay-green: it's a static parse; it cannot catch a paired-but-wrong stage BODY — that's leg 3's job. |
| 5 | **Planted-bad proof for leg 3** (throwaway copy `bad-skel` under this out dir; worktree untouched) | plant: `sed 's/ShowText($"talk_{npcId}"/ShowText($"reply_{npcId}"/'` in `world/WorldDirector.Talk.cs` (`leg5-plant.diff`, one line, in the PRODUCT talk arm — not in the proof); rebuild via engine `--build-solutions` rc=0; run DNA_TALK on the copy | **1 (RED)** | `leg5-dna_talk-PLANTED-BAD.log`: named `LA_GATE: FAIL — the reply opened the dialogue band's OWN talk_ node (node-keyed, dna_speak idiom — latched on the DialogueShown edge, node clock)` + `check ...: FAIL node='' latched=False`; `DNA_TALK_EXCHANGED` count = 0 | PAIRED CONTROL: copy restored verbatim (`diff -q` clean), rebuilt (rc=0), re-ran DNA_TALK → **rc=0 + `LA_GATE: PASS` + `DNA_TALK_EXCHANGED`** (`leg5-dna_talk-UNPLANTED-CONTROL.log`) — the plant, not the copy environment, caused the RED. The gate is proven RED-capable on the exact thing v0.6.0 ships. |

## What this SPOT verdict does NOT prove

- Not the full 49-leg battery on this tip (the 11 negative-control legs, windowed FX/SKY legs,
  ui_test, export gates ran at MC 11493's card close per the LEDGER row; the merge is a
  no-conflict fast-forward to `72d3d0a`). The release CI should still run the full battery on
  the tag.
- Not Windows behaviour (owner-playtest class, unchanged from v0.5.0's named limits).
- The leg-5 plant breaks the reply's band node-keying only; a different break class (e.g. the
  unlock-gate authority) was not independently planted here — the leg's refusals+exchange checks
  were verified on the wire in leg 3.

## Verdict basis

All four DoD legs GREEN on the exact tip 72d3d0a from a fresh worktree with the repo-pinned,
sha512-verified mono engine, under the savegate law with HOME isolation; the shipped increment's
leg (DNA_TALK) is green by name on two independent spawns AND proven RED-capable by a named,
paired planted-bad. Zero repo change, zero commits, zero pushes (master == origin == 72d3d0a
verified at end).

# VERDICT: PASS
