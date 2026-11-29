# Recovered at teardown from worktree scratch, deduped

These are the only durable artifacts found in the local worktree/scratch dirs that the repo did not already carry, and that are not superseded drafts of tracked truth files (LEDGER.md, ARCHITECTURE.md, STYLE_BIBLE.md, PREFLIGHT.md and the D2 proposal were dropped as older copies of documents the repo already versions).

Sources with run evidence worth keeping:
  10103-evidence           4  green-run1-capture.png linux-smoke-capture.png EVIDENCE.md green-run2-capture.png 
  11587-evidence           2  release-body.md EVIDENCE.md 
  11654-evidence           1  EVIDENCE.md 
  arch-clamp2              1  measurements.md 
  da-clamp2                1  findings.md 
  da-clamp3                1  findings.md 
  da-clamp4                1  findings.md 
  imagegen-fix             2  ROOT-CAUSE.md CLOSE-NOTE.md 
  s39-evidence             1  hollow.png 
  wave1-cards              8  s46.md s40.md s47.md s39.md s44.md imagegen-fix.md s41.md s38.md 

## Correction, same session
The commit that first wrote this file said the 22 files were committed. They were not: `git add` skipped them because the ruled admit list covers named shapes (`out/*.md`, `out/frames/*/*.png`, `out/logs/gate-*.log`, `evidence/*.md`) and my `recovered/<card>/…` layout matched none of them, so the whole tree was ignored by `.audits/**`. `git add -f` is the retired practice — force-adding bypasses the only gate that keeps run bulk out of history — so the files were re-laid into the admitted shapes instead: 18 documents as `evidence/<card>--<name>.md`, 4 capture frames as `out/frames/recovered/<card>--<name>.png`. The follow-up commit carries them.

Lesson recorded on the card: the pattern is doing real work, and the check that a banked artifact actually landed is `git ls-files`, not `git add` exiting 0.
