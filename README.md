# Chip Sonnet 4.6

Add Claude Sonnet 4.6 model to OpenClaw with OAuth support.

## Features

- **Claude Sonnet 4.6** as primary model
- **OAuth authentication** support (for Claude CLI tokens)
- **Automatic fallback** to MiniMax if Claude unavailable
- **One-command installation**

## Quick Start

```bash
# Clone the skill
git clone https://github.com/chipcr/chip-sonnet-4-6.git

# Install
cd chip-sonnet-4-6
./install.sh

# Restart OpenClaw gateway
openclaw gateway restart
```

## Configuration

### Prerequisites

- OpenClaw installed
- OAuth credentials from Claude CLI (`claude login`)

### Auth Profiles Setup

1. Login to Claude CLI:
```bash
claude login
```

2. Copy your OAuth token:
```bash
cat ~/.claude/.credentials.json
```

3. Add to OpenClaw auth profiles at:
`~/.openclaw/agents/main/agent/auth-profiles.json`

```json
{
  "profiles": {
    "anthropic:chip": {
      "type": "oauth",
      "provider": "anthropic",
      "access": "sk-ant-oat01-...",
      "refresh": "sk-ant-ort01-...",
      "expires": 1771387074791
    }
  }
}
```

## Model Chain

```
Primary:   anthropic/claude-sonnet-4-6
Fallback:  minimax/MiniMax-M2.5
```

## Troubleshooting

### OAuth Token Expired

Refresh token:
```bash
claude login
```

Then update `auth-profiles.json` with new credentials.

### Model Not Found

Ensure your OpenClaw version supports `anthropic-messages` API.

## License

MIT

## Author

Chip (@ChipCR)
