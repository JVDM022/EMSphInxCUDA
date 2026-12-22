# Rules for Claude sessions in this repository

This repository (JVDM022/EMSphInxCUDA) is a fork of EMsoft-org/EMSphInx.

- Never open a pull request, from any branch, against any repository, unless the user explicitly asks for one
  in that conversation. Never open one against the upstream repository (EMsoft-org/EMSphInx).
- Never push to `master` or `main`, in this fork or upstream.
- Work on the branch the user names (normally `windows-edition`). Never push to `claude/great-goldberg-etnn26`
  or any other branch unless the user explicitly asks for that branch.
- Keep `windows-edition` separate: don't merge it into other branches, and don't merge others into it unless asked.

`.claude/hooks/guard_git.py` enforces the first two rules.
