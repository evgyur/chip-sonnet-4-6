#!/bin/bash
set -e

echo "🚀 Chip Sonnet 4.6 Installer"
echo "============================"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check OpenClaw config exists
CONFIG_DIR="${HOME}/.openclaw"
if [ ! -d "$CONFIG_DIR" ]; then
    echo -e "${RED}Error: OpenClaw config not found at $CONFIG_DIR${NC}"
    echo "Please install OpenClaw first."
    exit 1
fi

CONFIG_FILE="$CONFIG_DIR/openclaw.json"
AUTH_FILE="$CONFIG_DIR/agents/main/agent/auth-profiles.json"

# Backup existing config
echo "📦 Backing up existing config..."
cp "$CONFIG_FILE" "$CONFIG_FILE.backup.$(date +%Y%m%d_%H%M%S)"

echo "🔧 Adding Claude Sonnet 4.6 model..."

# Create temporary JSON with new model
TMP_FILE=$(mktemp)

jq '
  # Add sonnet-4-6 model if not exists
  .models.providers.anthropic.models |= 
    if map(.id == "claude-sonnet-4-6") | any then 
      . 
    else 
      . + [{
        "id": "claude-sonnet-4-6",
        "name": "Claude Sonnet 4.6",
        "maxTokens": 8192,
        "contextWindow": 200000,
        "input": ["text", "image"],
        "cost": {
          "input": 0.003,
          "output": 0.015,
          "cacheRead": 0.0003,
          "cacheWrite": 0.00375
        }
      }]
    end |
  # Set as primary with minimax fallback
  .agents.defaults.model.primary = "anthropic/claude-sonnet-4-6" |
  .agents.defaults.model.fallbacks = ["minimax/MiniMax-M2.5"]
' "$CONFIG_FILE" > "$TMP_FILE"

mv "$TMP_FILE" "$CONFIG_FILE"

echo "✅ Model configuration updated!"

# Check OAuth setup
echo ""
echo "🔐 Checking OAuth configuration..."
if [ -f "$AUTH_FILE" ]; then
    if jq -e '.profiles | with_entries(select(.key | startswith("anthropic:"))) | length > 0' "$AUTH_FILE" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ OAuth profiles found${NC}"
        jq '.profiles | keys | map(select(startswith("anthropic:")))' "$AUTH_FILE"
    else
        echo -e "${YELLOW}⚠ No Anthropic OAuth profiles found${NC}"
        echo "   Run 'claude login' and update $AUTH_FILE"
    fi
else
    echo -e "${YELLOW}⚠ Auth profiles not found${NC}"
    echo "   Create at: $AUTH_FILE"
fi

echo ""
echo "📝 Current model chain:"
jq '.agents.defaults.model' "$CONFIG_FILE"

echo ""
echo -e "${GREEN}✅ Installation complete!${NC}"
echo ""
echo "Next steps:"
echo "  1. Ensure OAuth token is set in auth-profiles.json"
echo "  2. Run: openclaw gateway restart"
echo "  3. Test the bot!"
echo ""
echo "📚 See README.md for detailed OAuth setup instructions."
