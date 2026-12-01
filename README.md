# Startup Order: start Windows apps in a set order with delays

Startup Order is a tiny PowerShell script that launches your apps one after another when you log in to Windows. Windows normally starts everything at once, which can make apps fight for disk and network, or start before the thing they depend on (a VPN or proxy client, for example). Here you choose the order and the delay after each app, and the script can wait for a local port before it moves on.

![License: MIT](https://img.shields.io/badge/license-MIT-green)
![Platform: Windows](https://img.shields.io/badge/platform-Windows%2010%2F11-blue)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1-5391FE)

## Features

- Windows startup order from a plain `config.json`: name, path, process name, delay.
- Skips apps that are already running, and logs apps whose path does not exist.
- Optional wait for a local TCP port (for example until a proxy client listens) before the next app starts.
- Paths can use environment variables such as `%APPDATA%` or `%LOCALAPPDATA%`.
- Runs hidden through `start.vbs`, no console window.

## Requirements

- Windows 10 or 11 with Windows PowerShell 5.1 (already installed)

## Installation

1. Download or clone this repository to any folder.
2. Copy `config.example.json` to `config.json` and edit the app list.
3. Run it at logon, either way:
   - press `Win+R`, type `shell:startup`, and put a shortcut to `start.vbs` there; or
   - create a Task Scheduler task "At log on" that runs `wscript.exe "<folder>\start.vbs"`.

## Usage

Test it by hand:

```powershell
powershell -ExecutionPolicy Bypass -File .\start.ps1
```

Apps start in the order of the `apps` array. Results are written to `start.log` next to the script.

## Configuration

```json
{
  "initialDelaySeconds": 5,
  "apps": [
    { "name": "Telegram", "path": "%APPDATA%\Telegram Desktop\Telegram.exe", "process": "Telegram", "waitSeconds": 4 },
    { "name": "Proxy client", "path": "C:\Program Files\MyProxy\proxy.exe", "process": "proxy", "waitSeconds": 2, "waitForPort": 8080 }
  ]
}
```

| Field | Meaning |
|---|---|
| `initialDelaySeconds` | Pause before the first app, so the desktop can settle |
| `name` | Label used in the log |
| `path` | Full path to the executable (environment variables allowed) |
| `process` | Process name without `.exe`; if it is running, the app is not started again |
| `args` | Optional command-line arguments |
| `waitSeconds` | Pause after starting this app |
| `waitForPort` | Optional: wait up to 30 seconds until this local port is listening |

## How it works

`start.vbs` starts `start.ps1` hidden. The script reads `config.json`, and for each app checks the path and whether the process is already running, calls `Start-Process`, sleeps, and optionally polls `Get-NetTCPConnection` for the port.

## FAQ / Troubleshooting

**Nothing starts.** Check `start.log`. "config.json not found" means you did not copy the example. "missing <path>" means the path is wrong.

**An app starts twice.** Set `process` to the exact process name shown in Task Manager (without `.exe`).

**Also launched by Windows itself.** Disable that app in Settings, Apps, Startup, so only this script starts it.

## Contributing

Issues and pull requests are welcome.

## License

MIT, see [LICENSE](LICENSE).

## Credits

Written by morpheusadam.
