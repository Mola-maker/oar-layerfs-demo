# oar-layerfs-demo

LayerFS v2.0.0 host-mode FUSE runner for the provider-neutral OAR experiment
[`experiments/host-workspace-resume/`](https://github.com/botiverse/oar/issues/1485)
(`botiverse/oar#1485`).

OAR keeps its example provider-neutral; LayerFS-specific commands live here.

## What this runs

1. Initializes an isolated LayerFS v2.0.0 home, SQLite Store, and project on
   Linux ext4 (`$LAYERFS_ROOT`).
2. Forks two branches (`ws` and `other`), each with a `.workspace-id` sentinel
   matching its branch name.
3. Calls OAR's `experiments/host-workspace-resume/probe.ts` with:
   - `--restore`: `layerfs workspace mount demo/oar "$WS_REF" --host --path "$WS_CWD" --name "$WS_REF"`
   - `--release`: `layerfs workspace commit "host:$WS_REF" -m "release $WS_REF" || true; layerfs workspace unmount "host:$WS_REF"`
4. Verifies:
   - unmounted empty directory fails before `session()`;
   - wrong branch (`other`) fails sentinel check before `session()`;
   - Turn 1 writes `marker1` on the mounted tree;
   - after `dispose()`, the host replaces `marker.txt` with `marker2`, commits,
     and unmounts (confirming `marker.txt` is no longer visible and `cwd` is no
     longer mounted);
   - after remounting `ws` at the exact saved `cwd`, resuming the same native
     session ID reads `marker2` via a tool without echoing stale `marker1`.

## Prerequisites (Linux / WSL2)

- LayerFS `v2.0.0` (`1a8d46c`) built from source with `layerfs` on `PATH` and
  `layerfs-daemon` placed at `target/bundle/linux-x86_64/layerfs-daemon`.
- `fuse3` (`fusermount3`) and `/dev/fuse`.
- A local ext4 filesystem for `LAYERFS_ROOT` (not `tmpfs` `/tmp` and not
  `/mnt/c`).
- A checkout of `botiverse/oar` at `~/oar` with `pnpm install` completed.
- A configured local runtime supported by OAR (tested with `dsh 0.2.2-rc.5`
  reading its API key from `~/.dsh/.env`; no credentials are stored here).

## Run

```bash
bash run-live-demo.sh
```

## Recorded run

[`results.json`](results.json) is the redacted output from a run on Linux
x86_64 / WSL2 (Node `v24.22.2`):

- OAR: `33b27b4`
- LayerFS: `v2.0.0` (`1a8d46c`) host-mode FUSE
- Runtime: `dsh` `0.2.2-rc.5` (model route redacted as `redacted-local-route`)
- Result: `passed: true` (13/13 steps `ok: true`)
