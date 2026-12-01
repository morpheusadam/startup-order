' Runs start.ps1 hidden (no console window). Put a shortcut to this file in shell:startup,
' or register it with Task Scheduler at logon.
Set sh = CreateObject("WScript.Shell")
dir = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
sh.Run "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & dir & "\start.ps1""", 0, False
