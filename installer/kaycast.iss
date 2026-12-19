; Inno Setup script for KayCast
; 1. flutter build windows --release
; 2. Open this file in Inno Setup and press Compile.

#define AppName "KayCast"
#define AppVersion "0.4.0"
#define AppPublisher "Hirorims Kayombo"
#define AppExe "kaycast.exe"
#define BuildDir "..\build\windows\x64\runner\Release"

[Setup]
AppId={{6C1C4F7E-6B0A-4E3B-9C55-4B2C7B1A9E21}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
AppPublisherURL=https://github.com/kayombo-falcom/kaycast
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
OutputDir=Output
OutputBaseFilename=KayCast-Setup-{#AppVersion}
Compression=lzma2/ultra64
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
WizardStyle=modern
; KayCast's logo instead of Inno Setup's pictures; Windows picks the size
; for the screen's scaling.
WizardImageFile=wizard\large-164.bmp,wizard\large-246.bmp,wizard\large-328.bmp
WizardSmallImageFile=wizard\small-55.bmp,wizard\small-83.bmp,wizard\small-110.bmp,wizard\small-138.bmp
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
; KayCast's own update (lib/features/update) runs this setup silently with
; /UPDATE=1 and closes; open the new version as the same user.
Filename: "{app}\{#AppExe}"; Flags: nowait runasoriginaluser; Check: IsUpdate

[Code]
function IsUpdate: Boolean;
begin
  Result := ExpandConstant('{param:UPDATE|0}') = '1';
end;

// YouTube Live plays in Microsoft Edge WebView2. Windows 11 has it; on
// older PCs it is downloaded and installed before KayCast. If that fails,
// setup goes on: only YouTube Live needs it, and the app offers it later.
const
  WebView2Id = '{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}';
  WebView2Url = 'https://go.microsoft.com/fwlink/p/?LinkId=2124703';
  WebView2Setup = 'MicrosoftEdgeWebview2Setup.exe';

var
  DownloadPage: TDownloadWizardPage;

function WebView2Installed: Boolean;
var
  Version: String;
begin
  Result :=
    (RegQueryStringValue(HKLM, 'SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\' + WebView2Id, 'pv', Version) or
     RegQueryStringValue(HKCU, 'Software\Microsoft\EdgeUpdate\Clients\' + WebView2Id, 'pv', Version)) and
    (Version <> '') and (Version <> '0.0.0.0');
end;

procedure InitializeWizard;
begin
  DownloadPage := CreateDownloadPage('Getting Microsoft Edge WebView2',
    'KayCast uses it to play YouTube Live. This takes a moment.', nil);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  ResultCode: Integer;
begin
  Result := True;
  if (CurPageID <> wpReady) or WebView2Installed then Exit;
  DownloadPage.Clear;
  DownloadPage.Add(WebView2Url, WebView2Setup, '');
  DownloadPage.Show;
  try
    try
      DownloadPage.Download;
      Exec(ExpandConstant('{tmp}\' + WebView2Setup), '/silent /install', '',
        SW_HIDE, ewWaitUntilTerminated, ResultCode);
    except
      Log('WebView2 not installed: ' + GetExceptionMessage);
    end;
  finally
    DownloadPage.Hide;
  end;
end;
