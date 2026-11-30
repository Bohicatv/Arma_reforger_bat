# Arma Reforger Dedicated Server Watchdog (`start_server.bat`)

An automated Windows batch script that bootstraps SteamCMD, installs and updates the Arma Reforger Dedicated Server (`App ID: 1874900`), manages daily scheduled restarts, and provides automatic crash recovery.

---

## Folder Structure

The script manages everything inside `C:\Users\admin\Desktop\steamCMD\`:
(Note: Change to match yours.)

```text
C:\Users\admin\Desktop\steamCMD\
├── steamcmd.exe                  # Auto-downloaded & self-updated if missing
└── Arma_Reforger\
    ├── ArmaReforgerServer.exe    # Dedicated server binary
    ├── config.json               # Your server configuration file (required)
    ├── addons\                   # Workshop mods download & load directory
    ├── profile\                  # Server logs, bans, and session saves
    └── steamapps\                # SteamCMD manifest used for version tracking
```

---

## How It Works (Step-by-Step)

1. **First-Time Bootstrap (Skipped Automatically on Future Runs)**
   * Creates `C:\Users\admin\Desktop\steamCMD` if it does not exist.
   * Downloads and extracts `steamcmd.exe` from Valve's CDN (`://steamstatic.com`) if missing, then runs a one-time self-update (`+quit`).
   * Creates `C:\Users\admin\Desktop\steamCMD\Arma_Reforger` if it does not exist.
  
   * Important note: first time running the .bat will crash due to no config file if you didn't already place it in the server root folder.

2. **Smart Update & Conditional File Verification**
   * Reads the current installed `buildid` from `steamapps\appmanifest_1874900.acf`.
   * Checks SteamCMD for updates (`+app_update 1874900`).
   * **If up to date:** Skips full file verification for a fast boot.
   * **If a new build was installed (or fresh install):** Runs a full `+app_update 1874900 validate` pass to ensure all game files are intact.

3. **Scheduled Daily Restart (`00:00`)**
   * Calculates the exact number of seconds from the current system time until `00:00` (midnight) and passes it to Arma Reforger's native `-autoshutdown` flag.
   * At `00:00`, the server saves session data, disconnects players cleanly, checks SteamCMD for game/Workshop mod updates, and boots back up within 5 seconds.

4. **Crash Recovery**
   * If `ArmaReforgerServer.exe` crashes or closes unexpectedly, the watchdog waits 5 seconds, re-checks for updates, recalculates the remaining time until `00:00`, and relaunches the server automatically.

---

## Controls

| Action | How to Do It |
| :--- | :--- |
| **Start Server** | Double-click `start_server.bat` (ensure `config.json` is placed inside `Arma_Reforger\`). |
| **Restart & Update Now** | Click inside the console window -> press **`Ctrl + C`** -> press **`Y`** (if prompted). The server will reboot and check for updates in 5 seconds. |
| **Full Shutdown (Stay Offline)** | Click the **`X`** button in the top-right corner of the console window to close both the watchdog and the server immediately. |

---

## Active Launch Parameters

The server launches with the following CLI flags:

* **`-config`**: Points to `Arma_Reforger\config.json`.
* **`-profile`**: Stores logs, player data, and saves inside `Arma_Reforger\profile`.
* **`-addonDownloadDir` & `-addonsDir`**: Downloads and loads Workshop mods inside `Arma_Reforger\addons`.
* **`-addonsVerify`**: Verifies Workshop mod integrity on startup.
* **`-keepSessionSave`**: Preserves persistent session saves across restarts.
* **`-autoreload`**: Automatically reloads `config.json` when you save edits to the file.
* **`-freezeCheck`**: Monitors the main server thread and creates a crash dump if the server hangs.
* **`-logStats 30000`**: Logs server FPS, memory usage, and entity counts every 30 seconds.
* **`-autoshutdown <sec>`**: Triggers a graceful shutdown at `00:00` for the daily restart cycle.
* **FPS Cap**: Omitted so the server runs at **unlimited FPS**.

---

## Requirements & Firewall Ports

* **Configuration File:** Place your `config.json` at `C:\Users\admin\Desktop\steamCMD\Arma_Reforger\config.json` before launching.
* **Workshop Mod Auto-Updates:** Omit `"version"` from mod entries in `config.json` so the server automatically pulls the newest Workshop build on every restart.
* **Windows Firewall / Router Port Forwarding:**
  * **UDP `2001`** — Game traffic (`bindPort` / `publicPort`)
  * **UDP `17777`** — Steam A2S server browser queries (`a2s.port`)
  * **UDP `19999`** — BattlEye RCON (only needed if `rcon` is enabled for remote connections)
