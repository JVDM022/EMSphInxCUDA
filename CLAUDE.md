# Rules for Claude sessions in this repository

This repository (JVDM022/EMSphInxCUDA) started as a fork of EMsoft-org/EMSphInx and is now detached from it.

One branch, `claude/great-goldberg-etnn26` (the default branch), holds everything, sorted by platform:
- `app/`: the EMSphInx Remote app's code and page, shared by the Mac and Windows apps (one copy).
- `mac/`: Mac only (`make_app.sh` packs `app/` into `EMSphInx Remote.app`, README).
- `windows/`: Windows only (launcher `.bat`, shortcut script, `jpgscan.py` for image-folder scans, README).
- the GPU indexer, cluster scripts and performance report (`src/`, `include/`, `hpc/`, ...).

- Never open a pull request, from any branch, against any repository, unless the user explicitly asks for one
  in that conversation. Never open one against EMsoft-org/EMSphInx.
- Never push to `master` or `main`, here or upstream.
- Work on the branch the user names. Don't push to other branches unless the user explicitly asks.

`.claude/hooks/guard_git.py` enforces the first two rules.
