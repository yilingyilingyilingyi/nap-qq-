Option Explicit

Dim fso, shell, env, hubRoot, desktopDir, electronExe, cmd, arg, key, bypass
Set fso = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")
hubRoot = fso.GetParentFolderName(WScript.ScriptFullName)
desktopDir = fso.BuildPath(hubRoot, "desktop")
electronExe = fso.BuildPath(hubRoot, "runtime\electron\UnifiedIMHub.exe")

Sub RequireFile(relativePath)
    If Not fso.FileExists(fso.BuildPath(hubRoot, relativePath)) Then
        MsgBox "Missing file: " & relativePath & vbCrLf & _
            "Build dist and run node scripts/bundle-runtime.mjs first.", vbCritical, "Unified IM Hub"
        WScript.Quit 1
    End If
End Sub

Function QuoteArgument(value)
    Dim i, trailing
    ' WScript.Shell.Run expands percent references even inside quoted strings.
    If InStr(value, Chr(34)) Or InStr(value, "%") Or InStr(value, vbCr) Or InStr(value, vbLf) Then
        MsgBox "Unsupported quote, percent sign or newline in launch path or argument.", vbCritical, "Unified IM Hub"
        WScript.Quit 1
    End If
    trailing = 0
    For i = Len(value) To 1 Step -1
        If Mid(value, i, 1) <> "\" Then Exit For
        trailing = trailing + 1
    Next
    QuoteArgument = Chr(34) & value & String(trailing, "\") & Chr(34)
End Function

RequireFile "runtime\electron\UnifiedIMHub.exe"
RequireFile "runtime\node\node.exe"
RequireFile "desktop\main.cjs"
RequireFile "dist\index.js"

shell.CurrentDirectory = hubRoot
Set env = shell.Environment("Process")
For Each key In Array("HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY", "http_proxy", "https_proxy", "all_proxy")
    env.Remove key
Next
bypass = "127.0.0.1,localhost,::1,0.0.0.0,*.local"
env("NO_PROXY") = bypass
env("no_proxy") = bypass

Dim minimizedArg
minimizedArg = False
For Each arg In WScript.Arguments
    If CStr(arg) = "--minimized" Then
        minimizedArg = True
    Else
        MsgBox "Unsupported argument. Only --minimized is allowed.", vbExclamation, "Unified IM Hub"
        WScript.Quit 1
    End If
Next

cmd = QuoteArgument(electronExe) & " " & QuoteArgument(desktopDir)
If minimizedArg Then
    cmd = cmd & " --minimized"
End If
shell.Run cmd, 1, False
