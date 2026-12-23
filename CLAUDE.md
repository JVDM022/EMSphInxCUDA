# Rules for Claude sessions in this repository

This repository (JVDM022/EMSphInxCUDA) started as a fork of EMsoft-org/EMSphInx and is now detached from it.

One branch, `claude/great-goldberg-etnn26` (the default branch), holds everything:
- `mac/`: the EMSphInx Remote app. Its Python code and page are shared with Windows; a few things
  (image-folder scans, the opkssh setup) are switched on only when it runs on Windows.
- `windows/`: the Windows launcher and README; it starts the app from `mac/`.
- the GPU indexer, cluster scripts and performance report (`src/`, `include/`, `hpc/`, ...).

- Never open a pull request, from any branch, against any repository, unless the user explicitly asks for one
  in that conversation. Never open one against EMsoft-org/EMSphInx.
- Never push to `master` or `main`, here or upstream.
- Work on the branch the user names. Don't push to other branches unless the user explicitly asks.

`.claude/hooks/guard_git.py` enforces the first two rules.
