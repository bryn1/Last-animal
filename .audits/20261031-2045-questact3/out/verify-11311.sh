#!/usr/bin/env bash
# MC 11311 verify — re-runnable gate for the act-three tracker leg. Runs the
# two leg-L capture runs (baseline control + act-three-open pin) against the
# card worktree's CURRENT build, asserting the markers and the quest-row
# pixel bars. VERIFY_EXIT line is the gate's OWN exit code, captured from the
# process ($?), never from a pipe tail. Re-run law: holds the SAVEGATE
# convention (the runs write user://) and MUST run with an isolated HOME
# (XDG_DATA_HOME) so the owner's real profile is never touched.
set -uo pipefail
WT=${WT:-/home/claudecode/Games/la-work/11311}
GODOT=${GODOT:-$WT/engine/Godot_v4.7.2-stable_mono_linux_x86_64/Godot_v4.7.2-stable_mono_linux.x86_64}
PROJ=$WT/skeleton
OUT=${OUT:-/home/claudecode/Games/last-animal/.audits/20261031-2045-questact3/out}
ISO=${ISO:-/tmp/la11311-home}
export HOME=$ISO XDG_DATA_HOME=$ISO/.local/share XDG_CONFIG_HOME=$ISO/.config
export NUGET_PACKAGES=${NUGET_PACKAGES:-/home/claudecode/.nuget/packages}
CAPDIR=$OUT/frames/verify
QUEST_CROP="500x26+72+182"   # leg I law — same crop as ui_test.sh
fail() { echo "MC11311-VERIFY: FAIL — $*" >&2; }

mkdir -p "$CAPDIR" "$ISO/.local/share" "$ISO/.config"
RC=0
for S in 0 1; do
  N=$([ "$S" = 0 ] && echo base || echo act3)
  H=$(/usr/local/bin/graphical-test-helper.sh \
      --cmd "LA_QUESTLINE_ACT3=$S $GODOT --path $PROJ --script res://tests/ui/HudQuestAct3CaptureTest.cs > $CAPDIR/app-ql3-$N.log 2>&1" \
      --wait 6 --out "$CAPDIR/la-ql3-$N.png" 2>&1)
  [[ "$H" == *'RESULT=PASS'* ]] || { fail "run $N: capture not RESULT=PASS"; RC=1; }
  [[ "$(cat "$CAPDIR/app-ql3-$N.log" 2>/dev/null)" == *'LA_QUESTLINE_ACT3: PASS'* ]] \
    || { fail "run $N: LA_QUESTLINE_ACT3: PASS marker missing/RED (see app-ql3-$N.log)"; RC=1; }
done
# the semantic face: the act-three row painted by title+objective, not "none"
grep -q 'LA_QUESTLINE_ACT3: PASS — line=\[Quest: The Hollow — Reach hollow\] act3Active=q_h_arrival live=True' "$CAPDIR/app-ql3-act3.log" \
  || { fail "act run did not paint 'Quest: The Hollow — Reach hollow' with q_h_arrival Active (the F1 gap)"; RC=1; }
grep -q 'LA_QUESTLINE_ACT3: PASS — line=\[Quest: Answer in Tongue' "$CAPDIR/app-ql3-base.log" \
  || { fail "baseline run did not paint the act-one boot face (control)"; RC=1; }
# pixel bars (leg I bars, same crop/bars)
SD=$(convert "$CAPDIR/la-ql3-act3.png" -crop "$QUEST_CROP" +repage -colorspace Gray -format '%[fx:standard_deviation]' info:)
awk -v x="$SD" 'BEGIN { exit (x>=0.02)?0:1 }' || { fail "act3 quest-row stddev=$SD below bar"; RC=1; }
DSD=$(convert "$CAPDIR/la-ql3-base.png" "$CAPDIR/la-ql3-act3.png" -compose difference -composite -crop "$QUEST_CROP" +repage -colorspace Gray -format '%[fx:standard_deviation]' info:)
awk -v x="$DSD" 'BEGIN { exit (x>=0.01)?0:1 }' || { fail "base-vs-act3 diff stddev=$DSD below bar (row never repainted)"; RC=1; }
echo "MC11311-VERIFY: stddev=$SD diff=$DSD"
[ "$RC" -eq 0 ] && echo "MC11311-VERIFY: PASS — act-three tracker leg green (baseline control + act-three-open pin + pixel bars)"
echo "VERIFY_EXIT=$RC"
exit "$RC"
