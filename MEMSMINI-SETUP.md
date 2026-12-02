# memsmini Machine Setup Progress

Machine: **memsmini** — shared GPU training workstation. **hareee234 administers
the workstation and is not its primary training user.**

Last updated: 2026-12-01

Sources: read-only SSH inventory on 2026-12-01, user-provided fastfetch output,
and the user's description of the workstation's purpose and management role.
A later user-provided setup report and read-only SSH checks updated the repository,
GitHub access, Dev directory, and Conda installation status below.

## Machine and access

| Item | Details |
|---|---|
| Documentation name / SSH alias | `memsmini` |
| Actual hostname | `MEMSmini` |
| SSH command | `ssh memsmini` |
| SSH address / account | `100.113.103.12` / `hareee234` |
| Client configuration | [`ssh/config`](ssh/config), used by the Mac's `~/.ssh/config` symlink |
| OS / architecture | Ubuntu 24.04.4 LTS (Noble Numbat), x86_64 |
| Kernel | `6.8.1-1052-realtime` |
| Model | HP ENVY Desktop TE02-0xxx (user-provided fastfetch output) |
| CPU | Intel Core i9-12900K, 12th generation, 16 cores / 24 threads |
| Memory | Approximately 125.49 GiB usable, as reported by fastfetch |
| Discrete GPU | NVIDIA GeForce RTX 3060, 12288 MiB (12 GiB) VRAM |
| Integrated GPU | Intel Alder Lake-S GT1 (user-provided fastfetch output) |
| NVIDIA driver | `580.159.04` |
| Login shell | `/bin/bash` |

## Done

These entries record observed availability, not work performed during documentation.

| Config / Tool | Status | Notes |
|---|---|---|
| SSH access | Verified | Alias works for the `hareee234` account |
| NVIDIA driver / GPU visibility | Verified | `nvidia-smi` identifies the RTX 3060 and its 12 GiB VRAM |
| Git | Found | `/usr/bin/git` |
| tmux | Found | `/usr/bin/tmux` |
| fastfetch | Conflicting reports | Initial inventory recorded `/usr/bin/fastfetch`; later setup report says absent. Recheck before relying on it |
| Docker client | Found | `/usr/bin/docker`; daemon access and GPU container support not checked |

## Repository and development directories

- Reference checkout: `~/Dev/dotfile-combination`, using the SSH GitHub remote
  `git@github.com:AwesomenessReborn/dotfile-combination.git`.
- `gh` is installed and authenticated as `AwesomenessReborn`; SSH remote reads work.
- `~/Dev/projects` exists for code projects. Research data does not belong there;
  shared-machine data placement and backups still need an explicit policy.
- The checkout is a reference copy; its presence does not mean configurations
  have been deployed.

## Storage observed

| Device / mount | Observed size | Notes |
|---|---|---|
| NVMe root filesystem `/` | 1.83 TiB filesystem on an approximately 2 TB drive | ext4; OS and existing files |
| HDD `/mnt/sharedhdd` | 18.12 TiB filesystem on an approximately 20 TB drive | ext4; intended use, permissions, and backups unverified |
| Additional NVMe `nvme0n1` | 476.9 GiB device | No mount point shown by `lsblk`; contents and intended use unverified |

Device names are an inspection snapshot and are not persistent storage identifiers.
Do not infer a data placement policy from the existence of these mounts. Confirm
workstation-specific storage and backup arrangements before assigning paths for
datasets, recordings, checkpoints, or results; do not assume the Mac's Google
Drive desktop mount exists on this Linux workstation.

## Pending

| Area | Next step |
|---|---|
| Conda | `/opt/miniconda3` exists, consistent with the reported system-wide installation. Verify executable and environment access; establish per-user environments before training |
| Training framework | Identify the users' Python and framework requirements; verify PyTorch and CUDA availability inside the chosen environment |
| CUDA toolkit | `nvcc` was not found on the inspected PATH; determine whether a separate toolkit is required by actual workloads |
| Dotfiles | Reference checkout exists at `~/Dev/dotfile-combination`. Configuration deployment remains separate; inspect each destination before applying changes |
| Optional tools | Zsh, Neovim, and fnm were not found on the inspected PATH; install only if needed for administration |
| Shared storage | Confirm ownership, user permissions, capacity expectations, retention, and backup coverage |
| Maintenance | Establish maintenance windows, user coordination, and responsibility for driver and OS updates |

## Notes

### Administration scope

This is a shared training resource. Personal development preferences from the Mac,
MEMS, or hari-linux-pc should not automatically be applied to all users. Keep
per-user environment choices separate from shared driver, storage, and service
management. Coordinate disruptive maintenance with training users.

### Driver compatibility versus training environment

`nvidia-smi` reports CUDA 13.0 compatibility for the installed driver. This does not
prove that CUDA Toolkit 13.0 or a working Python GPU framework is installed.
Validate the intended framework within its Conda environment before recording
training readiness.

### Inspection limits

Tool discovery used a non-interactive SSH session. A tool missing from that PATH
may exist elsewhere or become available through interactive shell initialization.
The inspection did not read credentials or other users' environments, install
software, change configuration, or run a training workload.

For future setup, follow [`AI-BOOTSTRAP.md`](AI-BOOTSTRAP.md) and use this record
alongside the [`README.md` machine index](README.md#machines).
