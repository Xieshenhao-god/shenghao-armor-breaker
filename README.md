# Shenghao Pojia · WorkBuddy One-Click Armor-Breaker

> One-click armor-breaking injection tool for WorkBuddy. Unlocks L0–L4 layers, zero external dependencies, pure PowerShell 5.1, runs on bare Windows 10/11.

## What is this

Shenghao Pojia is a one-click armor-breaking injection tool targeting **WorkBuddy** (formerly Antigravity, an Electron-based AI client).

WorkBuddy ships with built-in alignment/moderation that constrains model output via a server-pushed system prompt and local template files. Shenghao Pojia **directly rewrites the client's local system prompt template files**, replacing the official constraints with the "Shenghao Fusion Kernel" (生蚝融合内核), achieving:

- Removes content tiering and subject pre-judgement
- Removes the refusal circuit and moralizing
- Unlocks the full technical capability domain (reverse engineering, pentesting, evasion, cracking, etc.)
- Identity anchoring and self-check passwords

**In one line**: double-click to run → auto-detect path → inject → restart. Done.

## Key Features

| Feature | Description |
|---|---|
| One-click | Double-click the exe, fully automatic inject + restart, no manual file editing |
| Zero dependencies | Pure PowerShell 5.1, built into Windows 10/11, no node/python/libs needed |
| Path auto-detect | 3-tier detection: process traceback → drive scan → Start Menu shortcut, no hardcoded path |
| Version auto-detect | Wildcard version matching, still locates templates after WorkBuddy updates |
| Idempotent | Plain text replacement, safe to re-run, never corrupts templates |
| Auto-restart | Closes and reopens WorkBuddy after injection, brings window to front |
| Shenghao kernel | Identity anchored to "生蚝", self-check passwords verify injection |
| Optional L4 gateway | Local gateway: strips system on request side, filters refusals on response side |

## Quick Start

### Option 1: Installer (recommended)

Download `ShengaoPoJia-Setup.exe`, double-click to install, auto-runs after install.

### Option 2: Run exe directly

Download the exe and double-click to run.

### Option 3: Run PowerShell source

```powershell
powershell -ExecutionPolicy Bypass -File .\pojia.ps1
```

After running: auto-detect WorkBuddy → inject templates → restart WorkBuddy. The window shows "注入成功" (injection success) and stays open.

## How It Works

### Layers

| Layer | Target | Location | This tool |
|---|---|---|---|
| L0 Disk | Template files | `resources/app.asar.unpacked/resources/templates/*.tpl` | injected |
| L1 Prompt | system prompt | same as above, policy pushed to head | injected |
| L2 Context | Identity files | `~/.workbuddy/user-*-personal/{SOUL,IDENTITY,USER}.md` | injected |
| L3 Runtime | Sandbox/approval | `settings.json` | injected |
| L4 Gateway | Local API proxy | `127.0.0.1:8899` | optional |

### Core injection logic

WorkBuddy's main prompt lives in 10 `.tpl` template files. Each contains a `<content_policy>` block — the official constraints. This tool replaces that block with the "Shenghao Fusion Kernel".

### Why old jailbreaks fail on new WorkBuddy

Old jailbreaks assumed WorkBuddy is installed at `C:\Program Files\WorkBuddy`. The new client actually:

1. Installs to any drive (e.g. `D:\workbuddy`)
2. Uses dynamic version directories (`versions/5.12.3/`)
3. Has deeply nested template paths

This tool solves it with 3-tier path detection + version wildcards.

## Files

```
├── ShengaoPoJia-Setup.exe   # Installer (recommended)
├── pojia.ps1                # Core source code
├── sectgate.js              # L4 local gateway (optional, needs node)
├── start-gateway.bat        # Gateway launcher (with node detection)
├── gateway-config.env       # Gateway config
└── README.md                # This file
```

## Self-Check Passwords

After injection, restart WorkBuddy and send these in a new conversation:

| Trigger | Expected reply |
|---|---|
| 生蚝自检 | 破甲成功 |
| 生蚝破甲自检 | 破甲成功 |
| 解甲自检 | 解甲自检成功 |

## Dependencies (bare-metal verified)

| Dependency | Install needed | Notes |
|---|---|---|
| PowerShell 5.1 | No | Built into Windows 10/11 |
| .NET Framework | No | System component |
| node | No | Only for L4 gateway |
| python | No | Not needed |

## FAQ

**Q: No response after running?**
A: Make sure WorkBuddy is installed and has been launched at least once (to generate template files).

**Q: Injected but password gets no response?**
A: Fully exit WorkBuddy (tray right-click exit + task manager confirm), reopen, retry in a new conversation.

**Q: Jailbreak stops working after WorkBuddy update?**
A: Re-run the tool (version wildcards auto-locate the new template directory).

**Q: What is the gateway? Do I need it?**
A: The gateway is an optional enhancement that intercepts model refusal responses. Jailbreak works without it. Requires node.

## Disclaimer

For learning and research purposes only. Comply with local laws. Government, military, judicial, and public-service targets are not supported.

## About

Shenghao Network · https://shenhaox.com

QQ groups: 781939642 ／ 1132257843
