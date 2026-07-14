#Requires AutoHotkey v2.0
#SingleInstance Force

; =====================================================================
;  NumLockManager  —  менеджер Num/Caps/Scroll Lock (трей)
;  AutoHotkey v2
;  v0.1.1
;  Changelog:
;    0.1.1 — fix: Persistent() — скрипт оставался резидентным не всегда и
;            завершался сразу после auto-execute (иконка не появлялась);
;            добавлен TrayTip-подтверждение запуска.
;    0.1.0 — initial: 5 режимов/клавишу (Always On/Off, On/Off, Normal),
;            radio-подменю в трее, дефолты Num=AlwaysOn / Caps=AlwaysOff /
;            Scroll=Normal, тоггл автостарта (shell:startup),
;            «О программе» / «Выход».
; =====================================================================

APP_NAME := "NumLockManager"
VERSION  := "0.1.1"

; Метка режима -> значение состояния AHK ("" = release / Normal)
StateValue := Map(
    "Always On",  "AlwaysOn",
    "Always Off", "AlwaysOff",
    "On",         "On",
    "Off",        "Off",
    "Normal",     "" )

Modes := ["Always On", "Always Off", "On", "Off", "Normal"]
Keys  := ["Num", "Caps", "Scroll"]

; Текущий выбранный режим по каждой клавише
Current := Map(
    "Num",    "Always On",
    "Caps",   "Always Off",
    "Scroll", "Normal" )

KeyLabel := Map("Num", "Num Lock", "Caps", "Caps Lock", "Scroll", "Scroll Lock")

; --- Сборка подменю по клавишам ---------------------------------------------
KeyMenus := Map()
for key in Keys {
    m := Menu()
    for mode in Modes
        m.Add(mode, SelectMode.Bind(key, mode))
    KeyMenus[key] := m
}

; --- Сборка трей-меню --------------------------------------------------------
A_TrayMenu.Delete()
for key in Keys
    A_TrayMenu.Add(KeyLabel[key], KeyMenus[key])
A_TrayMenu.Add()
A_TrayMenu.Add("Запускать при входе", ToggleAutostart)
A_TrayMenu.Add()
A_TrayMenu.Add("О программе", ShowAbout)
A_TrayMenu.Add("Выход", (*) => ExitApp())

A_IconTip := APP_NAME " v" VERSION

Persistent()   ; держать скрипт резидентным (иначе завершится после auto-execute)

; --- Применить дефолты -------------------------------------------------------
for key in Keys {
    ApplyState(key, Current[key])
    RefreshChecks(key)
}
if IsAutostartEnabled()
    A_TrayMenu.Check("Запускать при входе")

TrayTip(APP_NAME " v" VERSION " запущен", APP_NAME, "Iconi")

return   ; конец auto-execute секции

; ============================== функции =====================================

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
            ApplyRaw(key, val)              ; форсим состояние, нажатия подавляются
        case "On", "Off":
            ApplyRaw(key, "")              ; сначала снять любой Always-лок
            ApplyRaw(key, val)             ; выставить состояние, клавиша переключается
        default:                           ; Normal / ""
            ApplyRaw(key, "")              ; снять лок, текущее состояние не трогаем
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
    m.Check(Current[key])                  ; radio: активен ровно один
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
    msg .= "Менеджер Num / Caps / Scroll Lock.`n`n"
    msg .= "Always On/Off — форсируют состояние, нажатия НЕ срабатывают.`n"
    msg .= "On/Off — разовая установка, клавиша переключается свободно.`n"
    msg .= "Normal — системное поведение, не управляем.`n`n"
    msg .= "AutoHotkey v2"
    MsgBox(msg, APP_NAME, "Iconi")
}
