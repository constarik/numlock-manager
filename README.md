# NumLockManager

A transparent, auditable replacement for the small "lock-key" utilities that
control Num Lock, Caps Lock and Scroll Lock — in a single readable AutoHotkey v2
script. No binary, no installer, nothing hidden. You can read every line that
touches your keyboard before you run it.

Part of the [Uncloned Math](https://uncloned.work) toolset.

---

> ## ⚠️ Superseded by [uncloned-tray](https://github.com/constarik/uncloned-tray)
>
> **This repository is archived and no longer maintained.** Its functionality
> now lives on as the `NumLock` module inside
> **[UnclonedTray](https://github.com/constarik/uncloned-tray)**, which runs it
> alongside other small utilities under a single tray icon.
>
> Why the move: every standalone script here carried its own copy of the
> autostart logic and its own `#SingleInstance`. That guard only matches on the
> *file path*, so two copies of the same script in different folders happily run
> side by side — which caused real trouble for a sibling utility that moved
> files. One host process removes that whole class of bug structurally.
>
> The code below still works. It just isn't where development continues.

---

## Why this exists

The utility this replaces — the classic *NumLocker* — is a closed binary of
uncertain provenance. It gets repackaged and re-hosted by download aggregators
under different author names, with no source code anywhere to check. It works,
people have used it for years, but you are trusting an opaque executable to
install a keyboard hook. That is exactly the kind of thing worth *un*cloning:
same behaviour, fully in the open.

NumLockManager does what those tools do — force or free the lock keys, block
accidental presses, sit quietly in the tray — but as plain, inspectable code.

## Modes

Each of the three keys can be set to one of five modes, independently, from the
tray menu. Switching applies instantly.

| Mode          | Behaviour                                                        |
|---------------|-----------------------------------------------------------------|
| **Always On** | State forced ON; key presses are suppressed (the key is "dead"). |
| **Always Off**| State forced OFF; key presses are suppressed.                   |
| **On**        | Set ON once; the key toggles freely afterwards.                 |
| **Off**       | Set OFF once; the key toggles freely afterwards.               |
| **Normal**    | Not managed — system default behaviour.                        |

Defaults on launch: **Num = Always On**, **Caps = Always Off**, **Scroll = Normal**.

The forced states (`Always On/Off`) are held by the running script, which
re-applies the state whenever it changes — the same approach the older tools use
under the hood. It only works while the script is running.

## Install & run

1. Install [AutoHotkey **v2**](https://www.autohotkey.com/) (v1 will **not**
   work — the script uses v2 syntax).
2. Download `NumLockManager.ahk`.
3. Double-click it, or run it explicitly with the v2 interpreter:
   ```powershell
   & "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" ".\NumLockManager.ahk"
   ```
4. A tray icon appears. Everything is controlled from its menu.

**Autostart:** tick *"Run at startup"* in the tray menu — it creates a
shortcut in your user Startup folder (`shell:startup`). No admin rights needed.

**Tip:** if you downloaded the file and it silently refuses to start, unblock it
first (Windows marks downloaded files):
```powershell
Unblock-File ".\NumLockManager.ahk"
```

## A note on managed / corporate machines

This is the honest part most utilities skip.

A keyboard-lock tool installs a low-level keyboard hook. To an endpoint
protection / EDR system, "installs a keyboard hook + runs at login" is also the
signature of a keylogger — so on locked-down corporate machines these tools are
frequently blocked, quarantined, or simply prevented from starting. That is a
policy decision, not a bug in the tool.

Whether it runs depends entirely on your machine's policy. In one real test on a
managed corporate laptop the unsigned script did run — but do not assume that
generalises. If it doesn't start (no tray icon, no process in Task Manager, no
error), that's your environment blocking it, and the right move is to ask your
IT team rather than to fight the policy. A readable script like this one is far
easier to get approved than a nameless binary — you can hand them the source.

## Roadmap

None — this repository is archived. Development continues in
**[uncloned-tray](https://github.com/constarik/uncloned-tray)**, where the
per-key modes described above live on as the `NumLock` module, settings persist
in an INI, and a code-signed release remains the longer-term goal.

## License

[MIT](LICENSE) © 2026 Constantin Razinsky / Uncloned Math
