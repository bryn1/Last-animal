# Removal inventory — sizes measured before the deletion (du -sh)

| Path | Size | What it was |
|---|---|---|
| /home/claudecode/Games/last-animal | 2.4G | the main checkout, incl. .audits run history and build output |
| /home/claudecode/Games/la-work | 12G | six live worktrees (11303, 11311, 11312, 11840, 11891, 10103-evidence, 11587-evidence, 11654-evidence) |
| /home/claudecode/la-work | 6.4G | 50+ worktree dirs, most of them BROKEN pointers into /home/svarkor/last-animal/.git — the destroyed vm105 orchestrator's leftovers |
| /home/claudecode/Games/out | 236K | scratch, held only a .tmp dir |
| /home/claudecode/Games/la-triage-20261028 | 360K | the 2026-10-28 board-triage scratch scripts |
| /tmp/la-11891-mirror-* | ~1M | the nine byte-identical evidence copies parked during the MC 11891 merge |
| ~/.local/share/godot/app_userdata/Last Animal MC10519-DA-LEG | ~4K | an agent's isolated test savegame home, not player state |

Post-deletion verification is recorded in the close evidence, which lives outside the repo precisely so the teardown cannot delete its own proof.

## Deliberately kept: /home/claudecode/Games/.tools/godot (1.7G)
This is the pinned Godot 4.7.2 mono engine last-animal was built against. It is NOT this project's private footprint: 42 references to `Games/.tools` come from sibling projects (boo-knight and others), measured before removal. Deleting a shared tool under an instruction to delete one project's files would be collateral damage to live work I was not asked to touch. It is re-downloadable per `engine/PIN.txt` if the owner wants the 1.7 GB back; say so and it goes. `babayaga` was NOT inspected for references — standing do-not-read law on that tree.
