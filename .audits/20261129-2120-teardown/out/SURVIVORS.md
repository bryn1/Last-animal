# What survives the teardown, and why

1. **All project history and all evidence — on the remote.** `bryn1/last-animal` master carries every commit: the branch ancestry report in `BRANCHES.md` shows 0 local refs holding commits the remote lacks, and the evidence commit adds the run verdicts, close evidence, verify scripts and frames. A fresh clone after the deletion is the end-state proof (see the card's PROBE rows).
2. **The owner's savegame.** `~/.local/share/godot/app_userdata/Last Animal/savegame.json` is player state, not project state — it is what he accumulated playing, and it is nobody's work product, so it was never committed and is not recoverable from the remote. It is left in place and additionally copied to `/home/claudecode/last-animal-owner-savegame.json`. Both read sha256 prefix `fdd1cc43a512`, the invariant this fleet has checked before every gated run since October.
3. **The Mission Control record.** Cards, verdicts and this teardown card live on the board, not in the working tree.
4. **The pinned engine** at `Games/.tools/godot`, kept because sibling projects depend on it — see `REMOVED.md`.

## Known losses, named rather than glossed
- The two raw gate transcripts (~558 KB) leave with the deletion by design: the ruled durable set keeps raw transcripts out of the repo, and this folder was their only other copy. The named-marker summaries of the same runs are committed.
- Two of the three follow-up cards that came out of the last-animal review (empathy panel invisible below ~1136 px with a vacuously-green assertion; windowed gate legs whose RED could come from a race against process exit) were **cancelled by a board triage on 2026-11-24**, not by a ruling on their findings. If the project is being closed rather than paused, that is consistent. If it is not, those two defects have no open card and the knowledge is now only in the committed run evidence.
