#!/usr/bin/env python3
"""PreToolUse hook: block pull requests and pushes to master/main (see CLAUDE.md)."""
import json, re, sys

try:
	cmd = json.load(sys.stdin).get("tool_input", {}).get("command", "") or ""
except Exception:
	sys.exit(0)

def block(why):
	print("Blocked by .claude/hooks/guard_git.py: " + why + " (see CLAUDE.md). Ask the user instead.", file=sys.stderr)
	sys.exit(2)

c = " ".join(cmd.split())  # for the pull request checks
# pull requests: gh pr create, or a POST to .../pulls through the API
if re.search(r"\bgh\s+pr\s+create\b", c) or re.search(r"\bhub\s+pull-request\b", c):
	block("opening a pull request")
if re.search(r"\bgh\s+api\b", c) and re.search(r"/pulls\b(?!/\d)", c) and (re.search(r"-X\s*POST|--method\s+POST", c) or re.search(r"\s-[fF]\s|--field|--raw-field", c)):
	block("opening a pull request through the GitHub API")
# pushes to master / main, to upstream, or to everything at once
# only real "git push" commands: each command of a chain that starts with git [-C dir | -c x=y | --opt] push
pushes = [seg for seg in re.split(r"&&|\|\||;|\||\n", cmd)
		  if re.match(r"\s*(\S+=\S+\s+)*git(\s+(-C|-c)\s+\S+|\s+--?[\w-]+(=\S+)?)*\s+push\b", seg)]
for push in pushes:
	if re.search(r"(^|[\s:/+])(master|main)(\s|$)", push) or re.search(r"HEAD:(refs/heads/)?(master|main)\b", push):
		block("pushing to master/main")
	if re.search(r"emsoft-org", push, re.I) or re.search(r"\bupstream\b", push):
		block("pushing to the upstream repository")
	if re.search(r"--all\b|--mirror\b", push):
		block("pushing all branches")
sys.exit(0)
