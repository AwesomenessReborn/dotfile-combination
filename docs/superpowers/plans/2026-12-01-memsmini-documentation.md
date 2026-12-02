# memsmini Documentation Implementation Plan

> **For agentic workers:** Use superpowers:executing-plans for task-by-task execution. This is a documentation-only change; the user's request authorizes editing the existing checkout while it is open in VS Code.

**Goal:** Register memsmini as a shared GPU training workstation administered by hareee234.

**Architecture:** Follow the existing root-level machine setup documents, with a README index and a bootstrap reference. Separate observed state from intended setup and unresolved administration decisions.

**Tech Stack:** Markdown, Git, existing SSH client configuration.

**Spec:** Conversation requirements: retain the `memsmini` SSH alias; record the verified hardware and OS; describe hareee234 as administrator rather than primary training user; document Conda environments as the intended training workflow.

## Global Constraints

- Documentation changes only; no workstation configuration or software installation.
- Preserve existing uncommitted changes in SSH, shell, and btop configuration.
- Record the actual hostname as `MEMSmini` and the SSH alias as `memsmini`.
- Do not claim Conda, PyTorch, a CUDA toolkit, or dotfiles deployment is configured.
- Do not read or copy credentials, private keys, or other users' environments.
- Leave changes uncommitted for review; no staging or pushing in this task.

## Review Focus

- Alias and hostname differ in capitalization; retain both accurately.
- NVIDIA-SMI's CUDA 13.0 is driver compatibility, not proof of a toolkit.
- Missing tools on a non-interactive PATH do not establish system-wide absence.
- Mounted disks do not establish an approved shared storage or backup policy.
- Existing machine documents are historical records, not freshly verified inventories.

## Task 1: Add the machine record

**Files:** Create `MEMSMINI-SETUP.md`.

- [x] Record identity, purpose, administrator role, hardware, access, and inspection date.
- [x] Follow the existing Done / Pending / Notes structure.
- [x] Mark Conda training environments as intended, with installation and framework verification pending.
- [x] Record storage and shared-machine operating considerations without inventing policies.

## Task 2: Make the record discoverable

**Files:** Modify `README.md` and `AI-BOOTSTRAP.md`.

- [x] Add a machine index linking the two existing setup records and memsmini.
- [x] Include the new setup record in bootstrap discovery.

## Task 3: Verify and hand off

- [x] Check relative links in the new record and README machine index.
- [x] Run `git diff --check` for the changed tracked documentation and check new Markdown files for trailing whitespace.
- [x] Compare documented facts with the SSH inventory and user-provided fastfetch output.
- [x] Inspect the scoped diff and working-tree status; confirm existing configuration edits are preserved.
- [x] Report changed files and pending workstation decisions without installing anything.

## Execution Notes

The original documentation was prepared before the cross-machine reconciliation.
On 2026-12-01 the user authorized reconciling and merging the repository changes
and setting up the memsmini repository and Dev directories.
The setup record is the deliverable; environment creation, package installation,
storage policy changes, and service administration remain separate future work.
