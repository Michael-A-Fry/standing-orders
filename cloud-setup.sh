#!/bin/bash
# Set-up for every cloud session (public: no names, addresses or secrets here). The cloud environment's set-up
# script is three pasted lines (paste.sh beside the source of this file) that fetch this file at one fixed commit,
# check its sha256 and run it as root when the environment is built (first session, then about every 2 days).
# So: block 1 changes only with a new paste; block 2 reads the newest orders and skills from REF, no paste.
REF=${REF:-main}

# 1. Cloud sessions never stop to ask for permission (owner's decision); force-push and deleting main stay blocked.
mkdir -p /etc/claude-code
cat > /etc/claude-code/managed-settings.json <<'JSON'
{
  "permissions": {
    "denyInsteadOfPrompting": true,
    "allow": ["Bash", "Edit", "Write", "Read", "Glob", "Grep", "WebFetch", "WebSearch",
      "Agent", "Skill", "Artifact", "ArtifactComments", "ArtifactData", "SendUserFile",
      "NotebookEdit", "mcp__claude-code-remote", "mcp__github", "mcp__Gmail",
      "mcp__Google_Calendar", "mcp__Google_Drive", "mcp__Claude_Docs", "mcp__Todoist"],
    "deny": ["Bash(git push --force*)", "Bash(git push -f*)", "Bash(git push*--delete*main*)",
      "Bash(git branch -D main*)", "Bash(rm -rf /*)"]
  },
  "autoContinueAtUsageLimit": true,
  "autoMode": {"allow": ["$defaults",
    "Merging finished branches and pushing to main in Michael-A-Fry's own repos after checks pass is allowed. Force-push and deleting main stay blocked."]}
}
JSON

# 2. Standing orders (cloud-CLAUDE.md) and skills (skills/<name>/SKILL.md) from this repo, newest on REF.
t=$(mktemp -d); mkdir -p ~/.claude/skills
curl -fsSL --retry 3 --max-time 30 "https://codeload.github.com/Michael-A-Fry/standing-orders/tar.gz/refs/heads/$REF" \
  | tar -xz -C "$t" --strip-components=1
if [ "$(head -1 "$t/cloud-CLAUDE.md")" = "# How to work here" ] && [ "$(wc -l < "$t/cloud-CLAUDE.md")" -le 30 ]; then
  cp "$t/cloud-CLAUDE.md" ~/.claude/CLAUDE.md
fi
for d in "$t"/skills/*/; do
  [ -f "$d/SKILL.md" ] && rm -rf ~/.claude/skills/"$(basename "$d")" && cp -r "$d" ~/.claude/skills/
done
echo "cloud set-up: orders $(wc -l < ~/.claude/CLAUDE.md 2> /dev/null || echo 0) lines; skills: $(cd ~/.claude/skills && echo *)"
exit 0  # a failed fetch must not stop the session from starting
