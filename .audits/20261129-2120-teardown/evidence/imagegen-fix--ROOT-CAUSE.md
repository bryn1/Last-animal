# imagegen.service dead on vm100 — ROOT CAUSE (MC 10534 / 10026.34.1)

**Verdict: MOVED-vs-DELETED = DELETED. Deliberate, owner-approved cleanup — NOT 18:00Z maintenance collateral.**
Per the task brief's stop condition (deliberate removal = owner decision), the tree was **not rebuilt**. Evidence below.

## Failure (VERIFIED this session, 2026-10-12 ~23:1xZ)
- `imagegen.service` is a SYSTEM unit (`/etc/systemd/system/imagegen.service`, static, User=a3090),
  NOT a user unit — the brief's "systemctl --user" wording is wrong; the unit is simply absent in
  the a3090 user scope (`Unit imagegen.service could not be found`).
- `systemctl status imagegen.service` → `failed (Result: exit-code)`, `Failed at step CHDIR`
  (`WorkingDirectory=/opt/imagegen/ComfyUI` absent). Last healthy run: **Oct 9 20:16:11Z → 20:23:04Z**
  (prompt executed in 33.61 s, clean stop; gpu-window events log confirms `close: done rc=0`).
- `gpu-window open` at 20:17/20:40/20:52Z each: llama-swap stopped → imagegen CHDIR-fails → auto-
  rollback, llama-swap restored each time (`events.log`). **No GPU work is left running** — the
  swap mechanism fail-safed correctly; vm100 serves qwen3.8-27b normally (23136 MiB).

## What removed /opt/imagegen (VERIFIED — sudo journal, vm100)
```
Oct 12 10:13:33 vm100-32b sudo[556944]: a3090 : PWD=/home/a3090 ; USER=root ; COMMAND=/usr/bin/rm -rf -- /opt/imagegen
```
Same batch (10:13:32–33Z) removed 20 `/opt/llama/builds/<sha>` dirs, then `fstrim` — this is the
**vm-cleanup 2026-10-12 Class-B action**, run over ssh from **192.168.5.231 (VM350)** as a3090
(sshd: `Accepted publickey for a3090 from 192.168.5.231`, key = VM350 claudecode seat key,
`aCrKJvuJ…`, verified against `/home/claudecode/.ssh/*.pub`).

## Owner-approval artifact
- Audit dir (VM350) `~/audits/vm-cleanup-2026-10-12/`: `CLASS-B.md` row —
  `vm100 | /opt/imagegen (ComfyUI; models 43G: qwen-image-edit-2511-Q6_K 16.9G, qwen-image-2512-Q6_K 16.8G,
  qwen_2.5_vl_7b_fp8 9.4G, loras 1.7G; venv 7.8G) | 51G | ... | Owner decision (recent install, may be wanted)`;
  `SUMMARY.md` (Class A) 09:22Z; the /opt/imagegen rm followed at 10:13:33Z.
- Fleet canon `agent-town/orchestrator/MEMORY.md` line 3: `CLEANUP 10-12 (OWNER-APPROVED; AUDIT ~/audits/vm-cleanup-2026-10-12/):
  DELETED FOR GOOD=… vm100 /opt/imagegen (UNITS LEFT DISABLED)+OLD llama BUILDS`.
- The literal owner quote is **not** in the audit dir — the approval lives in the owner chat the
  cleanup ran under ("may be wanted" was the flagged caveat). Verbatim quote = not recovered here.

## CONTRADICTION (why this is an owner/parent decision, not mine)
- The SAME MEMORY.md (DESIGN LAB section, line 63) still describes vm100 imagegen as the LIVE image
  path (`/opt/imagegen ComfyUI --offline 127.0.0.1:8188 … MCP generate_image+image_window`) and
  MC 10534 (20:48Z, parent 10517, C' critical path) orders a restore. Cleanup (10:12h) removed it
  BEFORE the art wave (10-12 evening) needed it. Repo-vs-runtime disagreement → owner ruling (rule 2).
- No retirement artifact exists: no README/commit says "imagegen retired". The units are left in
  place, `imagegen.service` intact and byte-identical to its source
  (`~/design-lab/ops/vm100/imagegen.service`).

## Rebuild cost if the owner says GO (smaller than feared)
The whole **deploy spine survives on VM350**: `~/design-lab/ops/vm100/` —
`imagegen.service` (== live), `imagegen-run` (CLI, shebang `/opt/imagegen/venv/bin/python`),
`extra_model_paths.yaml`, `workflow-t2i.json`, `workflow-edit.json`, `gpu-window`,
`gpu-window-closed`, `knut-loop-gpu-window.conf`; and the MCP server `~/design-lab/ops/imagegen-mcp/imagegen_mcp_server.py`
(unchanged, points at `a3090@192.168.5.230`).
Needed on vm100 (≈**45 GB re-download**, Apache-2.0 models — MEMORY.md already deems them
"re-downloadable"; /opt has 676 G free; HF reachable from VM350, CDN fast — measured):
- `Comfy-Org/Qwen-Image-Diffusers-ComfyUI` GGUF `qwen-image-2512-Q6_K.gguf` (~16.8 G)
- `Comfy-Org/Qwen-Image-Edit-Diffusers-ComfyUI` GGUF `qwen-image-edit-2511-Q6_K.gguf` (~16.9 G)
- `qwen_2.5_vl_7b_fp8_scaled.safetensors` (~9.4 G), `qwen_image_vae.safetensors` (~0.25 G)
- `Qwen-Image-2512-Lightning-8steps-V1.0-bf16.safetensors` + `Qwen-Image-Edit-2511-Lightning-8steps-V1.0-bf16.safetensors` (~1.7 G)
- BEN2 `BEN2_Base.pth` (small, MIT) + `ben2` python pkg
- ComfyUI v0.39.0 clone + venv (`--offline` at runtime; install needs network)
Staged ready-to-run script: `restore-plan.sh` beside this file. The live unit files need **no edits** —
recreate at the SAME canonical path `/opt/imagegen` and the existing unit + `imagegen-run` symlink
(`/usr/local/bin/imagegen-run`) activate as-is. Rollback = `rm -rf /opt/imagegen` again (units inert by design,
never enabled at boot; gpu-window auto-rolls-back on unhealthy open).

## S46 impact (MC 10517)
The 4 staged prompts in `/home/svarkor/last-animal/.audits/202610121830-s46/out/targets/prompts-draft.json`
cannot render until the tree is restored. S46 is blocked on the owner GO, NOT on further diagnosis.

## What I did NOT do (and why)
- Did NOT rebuild: deliberate owner-approved deletion + no owner ruling to restore yet (brief stop condition).
- Did NOT touch llama-swap / the GPU / any unit state. vm100 left exactly as found (imagegen failed-inactive is inert;
  llama-swap active).
- No agent-town commit: **no config/unit change was made**, so there is nothing to commit without inventing one.
  The RCA itself is staged in agent-town `infra/services/vm100/` on a branch (see git branch pointer) for the trail.
