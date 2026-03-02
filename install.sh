#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CURSOR_DIR="$HOME/.cursor"
RULES_DIR="$CURSOR_DIR/rules"
SKILLS_DIR="$CURSOR_DIR/skills"
MCP_FILE="$CURSOR_DIR/mcp.json"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}[ok]${NC} $1"; }
warn()  { echo -e "${YELLOW}[skip]${NC} $1"; }
err()   { echo -e "${RED}[err]${NC} $1"; }

echo ""
echo "  oh-my-cursor installer"
echo "  ======================"
echo ""

# --- Rules ---
mkdir -p "$RULES_DIR"
for f in "$SCRIPT_DIR"/rules/*.md; do
  name="$(basename "$f")"
  dest="$RULES_DIR/$name"
  if [ -f "$dest" ]; then
    warn "rules/$name already exists, skipping (delete it first to reinstall)"
  else
    cp "$f" "$dest"
    info "rules/$name installed"
  fi
done

# --- Skills ---
mkdir -p "$SKILLS_DIR"
for d in "$SCRIPT_DIR"/skills/*/; do
  name="$(basename "$d")"
  dest="$SKILLS_DIR/$name"
  if [ -d "$dest" ]; then
    warn "skills/$name/ already exists, skipping"
  else
    cp -r "$d" "$dest"
    info "skills/$name/ installed"
  fi
done

# --- MCP servers (merge, never overwrite) ---
if [ ! -f "$MCP_FILE" ]; then
  echo '{"mcpServers":{}}' > "$MCP_FILE"
  info "created $MCP_FILE"
fi

if command -v python3 &>/dev/null; then
  python3 - "$MCP_FILE" "$SCRIPT_DIR/mcp-servers.json" << 'PYEOF'
import json, sys

mcp_path, new_servers_path = sys.argv[1], sys.argv[2]

with open(mcp_path) as f:
    config = json.load(f)

with open(new_servers_path) as f:
    new_servers = json.load(f)

if "mcpServers" not in config:
    config["mcpServers"] = {}

added = []
skipped = []
for name, value in new_servers.items():
    if name in config["mcpServers"]:
        skipped.append(name)
    else:
        config["mcpServers"][name] = value
        added.append(name)

with open(mcp_path, "w") as f:
    json.dump(config, f, indent=2, ensure_ascii=False)
    f.write("\n")

for name in added:
    print(f"\033[0;32m[ok]\033[0m MCP server '{name}' added")
for name in skipped:
    print(f"\033[1;33m[skip]\033[0m MCP server '{name}' already exists")
PYEOF
else
  err "python3 not found, skipping MCP merge. Manually add servers from mcp-servers.json"
fi

echo ""
echo "  Done! Restart Cursor to activate."
echo ""
