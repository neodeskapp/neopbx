; The NSIS installer's own steps (electron-builder.yml, nsis.include).
;
; Uninstalling takes the account's fax printer out of Windows (docs/desktop-fax.md):
; the app knows which printer is this account's and removes it, asking for
; elevation when Windows wants it. An update runs the old uninstaller too, with
; isUpdated set: then the printer stays, and a fax being sent is not touched
; (the phone system sends it, not the app).
!macro customUnInstall
  ${ifNot} ${isUpdated}
    ExecWait '"$INSTDIR\${APP_EXECUTABLE_FILENAME}" --fax-printer-remove'
  ${endIf}
!macroend
