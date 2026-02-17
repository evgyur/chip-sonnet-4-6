---
name: chip-sonnet-4-6
description: Add Claude Sonnet 4.6 model to OpenClaw with OAuth support and MiniMax fallback.
triggers:
  - chip-sonnet
  - sonnet-4-6
  - claude-4-6
---

# Chip Sonnet 4.6

Configure OpenClaw to use Claude Sonnet 4.6 as the primary model with OAuth authentication.

## Installation

Run the install script:

```bash
./install.sh
```

## What It Does

1. Adds `claude-sonnet-4-6` model to Anthropic provider
2. Sets it as the primary model
3. Configures MiniMax as fallback
4. Preserves existing auth profiles

## Manual Setup

If you prefer manual configuration, add this to your `openclaw.json`:

```json
{
  "models": {
    "providers": {
      "anthropic": {
        "baseUrl": "https://api.anthropic.com",
        "api": "anthropic-messages",
        "models": [
          {
            "id": "claude-sonnet-4-6",
            "name": "Claude Sonnet 4.6",
            "maxTokens": 8192,
            "contextWindow": 200000,
            "input": ["text", "image"],
            "cost": {
              "input": 0.003,
              "output": 0.015
            }
          }
        ]
      }
    }
  },
  "agents": {
    "defaults": {
      "model": {
        "primary": "anthropic/claude-sonnet-4-6",
        "fallbacks": ["minimax/MiniMax-M2.5"]
      }
    }
  }
}
```

## OAuth Setup

This skill requires OAuth authentication. Get your token:

```bash
# Login via Claude CLI
claude login

# Extract token
cat ~/.claude/.credentials.json | jq '.claudeAiOauth.accessToken'
```

Add to `auth-profiles.json`:

```json
{
  "profiles": {
    "anthropic:chip": {
      "type": "oauth",
      "provider": "anthropic",
      "access": "your-oauth-token"
    }
  },
  "lastGood": {
    "anthropic": "anthropic:chip"
  }
}
```

## Verification

After installation, verify:

```bash
# Check config
cat ~/.openclaw/openclaw.json | jq '.agents.defaults.model'

# Check auth
cat ~/.openclaw/agents/main/agent/auth-profiles.json | jq '.profiles | keys'

# Restart gateway
openclaw gateway restart
```

## See Also

- [Claude API Docs](https://docs.anthropic.com)
- [OpenClaw Docs](https://docs.openclaw.ai)
