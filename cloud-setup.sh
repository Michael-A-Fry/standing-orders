#!/bin/bash
# Set-up for every cloud session (public: no names, addresses or secrets here). The cloud environment's set-up
# script is three pasted lines (paste.sh beside the source of this file) that fetch this file at one fixed commit,
# check its sha256 and run it as root when the environment is built (first session, then about every 2 days).
# So: block 1 changes only with a new paste; block 2 reads the newest orders and skills from REF, no paste.
REF=${REF:-main}

# 1. Cloud sessions never stop to ask for permission (owner's decision); force-push and deleting main stay blocked.
#    His mail, calendar, Drive and tasks are out of reach here (the owner, 22 Dec): a connector's tools are mcp__<random id>__<tool> in the
#    cloud, the id's third part starting with 4 (seen 21 Dec); Claude's own servers do not match, add_repo among them.
mkdir -p /etc/claude-code
cat > /etc/claude-code/managed-settings.json <<'JSON'
{
  "permissions": {
    "denyInsteadOfPrompting": true,
    "allow": ["Bash", "Edit", "Write", "Read", "Glob", "Grep", "WebFetch", "WebSearch",
      "Agent", "Skill", "Artifact", "ArtifactComments", "ArtifactData", "SendUserFile",
      "NotebookEdit", "mcp__claude-code-remote", "mcp__github"],
    "deny": ["mcp__*-*-4*-*-*__*", "mcp__claude_ai_*", "mcp__plugin_instagram*", "Bash(git push --force*)", "Bash(git push -f*)", "Bash(git push * --force*)", "Bash(git push * -f*)",
      "Bash(git push * +*)", "Bash(git push*--mirror*)", "Bash(git push*--delete*main*)", "Bash(git push* :main*)",
      "Bash(git branch -D main*)", "Bash(rm -rf /*)"]
  },
  "autoContinueAtUsageLimit": true,
  "autoMode": {"allow": ["$defaults",
    "Merging finished branches and pushing to main in Michael-A-Fry's own repos after checks pass is allowed. Force-push and deleting main stay blocked."]}
}
JSON

# 2. Standing orders (cloud-CLAUDE.md) and skills (every file named in skills.txt) from this repo, newest on REF.
#    Only raw.githubusercontent.com: a cloud session is refused GitHub's tarballs (403, 19 Dec 2026).
get() { curl -fsSL --retry 3 --max-time 20 "https://raw.githubusercontent.com/Michael-A-Fry/standing-orders/$REF/$1"; }
t=$(mktemp -d); got=""
get cloud-CLAUDE.md > "$t/orders" || true
if [ "$(head -1 "$t/orders")" = "# How to work here" ] && [ "$(wc -l < "$t/orders")" -le 30 ]; then
  mkdir -p ~/.claude && cp "$t/orders" ~/.claude/CLAUDE.md
else mkdir -p ~/.claude; echo "- THE STANDING ORDERS DID NOT LOAD. Say so in the first line of your first reply and of every report. Until a person says go on: read only; no push, delete, spend or message." > ~/.claude/CLAUDE.md
fi
get skills.txt > "$t/list" || echo "cloud set-up: the skills list did not download"
while IFS= read -r f; do
  [[ $f =~ ^skills/[A-Za-z0-9_-]+/[A-Za-z0-9_./-]+$ && $f != *..* ]] || continue
  if get "$f" > "$t/part"; then mkdir -p "$t/$(dirname "$f")" && mv "$t/part" "$t/$f"; else echo "cloud set-up: $f did not download"; fi
done < "$t/list"
for d in "$t"/skills/*/; do
  [ -f "$d/SKILL.md" ] || continue
  n=$(basename "$d"); mkdir -p ~/.claude/skills; rm -rf ~/.claude/skills/"$n"; cp -r "$d" ~/.claude/skills/"$n"; got="$got $n"
done
echo "cloud set-up: orders $(wc -l < ~/.claude/CLAUDE.md 2> /dev/null || echo 0) lines; skills from git:${got:- none}"
exit 0  # a failed download must not stop the session from starting
