#Requires AutoHotkey v2.0
#SingleInstance Force

; =====================================================================
;  NumLockManager  —  Num/Caps/Scroll Lock manager (tray)
;  AutoHotkey v2
;  v0.1.2
;  Changelog:
;    0.1.2 — i18n: UI and code comments switched to English.
;    0.1.1 — fix: Persistent() — script sometimes exited right after the
;            auto-execute section (tray icon never appeared);
;            added a startup TrayTip confirmation.
;    0.1.0 — initial: 5 modes per key (Always On/Off, On/Off, Normal),
;            radio tray submenus, defaults Num=AlwaysOn / Caps=AlwaysOff /
;            Scroll=Normal, autostart toggle (shell:startup),
;            About / Exit.
; =====================================================================

APP_NAME := "NumLockManager"
VERSION  := "0.1.2"

; Mode label -> AHK state value ("" = release / Normal)
StateValue := Map(
    "Always On",  "AlwaysOn",
    "Always Off", "AlwaysOff",
    "On",         "On",
    "Off",        "Off",
    "Normal",     "" )

Modes := ["Always On", "Always Off", "On", "Off", "Normal"]
Keys  := ["Num", "Caps", "Scroll"]

; Current selected mode per key
Current := Map(
    "Num",    "Always On",
    "Caps",   "Always Off",
    "Scroll", "Normal" )

KeyLabel := Map("Num", "Num Lock", "Caps", "Caps Lock", "Scroll", "Scroll Lock")

; --- Build per-key submenus --------------------------------------------------
KeyMenus := Map()
for key in Keys {
    m := Menu()
    for mode in Modes
        m.Add(mode, SelectMode.Bind(key, mode))
    KeyMenus[key] := m
}

; --- Build tray menu ---------------------------------------------------------
A_TrayMenu.Delete()
for key in Keys
    A_TrayMenu.Add(KeyLabel[key], KeyMenus[key])
A_TrayMenu.Add()
A_TrayMenu.Add("Run at startup", ToggleAutostart)
A_TrayMenu.Add()
A_TrayMenu.Add("About", ShowAbout)
A_TrayMenu.Add("Exit", (*) => ExitApp())

A_IconTip := APP_NAME " v" VERSION

Persistent()   ; keep the script resident (otherwise it exits after auto-execute)

; --- Apply defaults ----------------------------------------------------------
for key in Keys {
    ApplyState(key, Current[key])
    RefreshChecks(key)
}
if IsAutostartEnabled()
    A_TrayMenu.Check("Run at startup")

TrayTip(APP_NAME " v" VERSION " started", APP_NAME, "Iconi")

return   ; end of auto-execute section

; ============================== functions ===================================

ApplyRaw(key, rawVal) {
    switch key {
        case "Num":    SetNumLockState(rawVal)
        case "Caps":   SetCapsLockState(rawVal)
        case "Scroll": SetScrollLockState(rawVal)
    }
}

ApplyState(key, mode) {
    global StateValue
    val := StateValue[mode]
    switch val {
        case "AlwaysOn", "AlwaysOff":
            ApplyRaw(key, val)             ; force state, key presses suppressed
        case "On", "Off":
            ApplyRaw(key, "")             ; release any existing Always lock first
            ApplyRaw(key, val)            ; set state, key still toggles
        default:                          ; Normal / ""
            ApplyRaw(key, "")             ; release lock, leave current state as-is
    }
}

SelectMode(key, mode, *) {
    global Current
    Current[key] := mode
    ApplyState(key, mode)
    RefreshChecks(key)
}

RefreshChecks(key) {
    global Current, KeyMenus, Modes
    m := KeyMenus[key]
    for mode in Modes
        m.Uncheck(mode)
    m.Check(Current[key])                 ; radio: exactly one active
}

AutostartLinkPath() {
    global APP_NAME
    return A_Startup "\" APP_NAME ".lnk"
}

IsAutostartEnabled() {
    return FileExist(AutostartLinkPath()) ? true : false
}

ToggleAutostart(itemName, itemPos, myMenu) {
    if IsAutostartEnabled() {
        FileDelete(AutostartLinkPath())
        myMenu.Uncheck(itemName)
    } else {
        FileCreateShortcut(A_ScriptFullPath, AutostartLinkPath(), A_ScriptDir)
        myMenu.Check(itemName)
    }
}

ShowAbout(*) {
    global APP_NAME, VERSION
    msg := APP_NAME " v" VERSION "`n`n"
    msg .= "Num / Caps / Scroll Lock manager.`n`n"
    msg .= "Always On/Off  — state is forced, key presses are suppressed.`n"
    msg .= "On / Off       — set once, key toggles freely afterwards.`n"
    msg .= "Normal         — not managed, system default.`n`n"
    msg .= "AutoHotkey v2"
    MsgBox(msg, APP_NAME, "Iconi")
}
