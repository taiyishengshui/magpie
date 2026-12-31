[Setup]
; The app checks this Inno Setup registration in internal/shortcut.
AppId=ai.usemagpie.magpie.fork
AppName=Magpie (fork)
AppVersion=dev
DefaultDirName={localappdata}\Programs\Magpie Fork
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename=Magpie-Setup-windows-amd64
SetupIconFile=..\..\internal\gui\icon-windows.ico
UninstallDisplayIcon={app}\magpie.exe
RestartApplications=no

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "ja"; MessagesFile: "compiler:Languages\Japanese.isl"
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "ko"; MessagesFile: "compiler:Languages\Korean.isl"

[CustomMessages]
en.CleanupFailed=Magpie could not disconnect its agents or remove its system hooks. Close Magpie and try uninstalling again. (Code: %1)
ja.CleanupFailed=Magpie はエージェントの接続解除またはシステムへの登録の解除に失敗しました。Magpie を終了し、もう一度アンインストールしてください。(コード: %1)
de.CleanupFailed=Magpie konnte seine Agenten nicht trennen oder seine Systemeinträge nicht entfernen. Schließen Sie Magpie und versuchen Sie es erneut. (Code: %1)
ko.CleanupFailed=Magpie에서 에이전트 연결을 끊거나 시스템 등록을 제거하지 못했어요. Magpie를 종료한 뒤 다시 제거해 주세요. (코드: %1)

[Files]
Source: "..\..\dist\magpie.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\Magpie"; Filename: "{app}\magpie.exe"; WorkingDir: "{app}"

[Code]
procedure CurUninstallStepChanged(Step: TUninstallStep);
var
  Exe: String;
  ResultCode: Integer;
begin
  if Step <> usUninstall then
    exit;
  Exe := ExpandConstant('{app}\magpie.exe');
  if not FileExists(Exe) then
    exit;
  { Disconnect agents and remove Magpie's system hooks before deleting the
    executable. Keep its settings and provider data for reinstalling. }
  if not Exec(Exe, 'uninstall --yes --keep-data', ExpandConstant('{app}'),
              SW_HIDE, ewWaitUntilTerminated, ResultCode) or (ResultCode <> 0) then
  begin
    Log(Format('magpie uninstall --yes --keep-data: %d', [ResultCode]));
    RaiseException(FmtMessage(CustomMessage('CleanupFailed'), [IntToStr(ResultCode)]));
  end;
end;
