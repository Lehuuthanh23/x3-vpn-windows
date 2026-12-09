; X3 VPN - Inno Setup script (Windows x64)
; Build: chuong windows/packaging/build_windows.ps1 hoac chay ISCC:
;   "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" windows\packaging\x3vpn_setup.iss
;
; Yu cau truc:
;   build\windows\x64\runner\Release\  (do `flutter build windows --release` tao)
;   redist\vc_redist.x64.exe           (tai tu Microsoft, xem build_windows.ps1)

#define AppName "X3 VPN"
#define AppVersion "1.0.5"
#define AppPublisher "X3 VPN"
; Ten Windows Service ma wireguard_flutter tao (interfaceName 'x3'),
; KHONG phai `WireGuardTunnel$x3` nhu CLI wireguard-windows.
#define WireguardServiceName "x3"
; Scheduled task tu app (tu mat + khoi dong cung Windows).
#define AutoDisconnectTask "X3VPN_AutoDisconnect"
#define StartAtLogonTask "X3VPN_StartAtLogon"

[Setup]
AppId={{B8A9D5A1-6C7E-4D2E-9F1A-3B5C7D9E1F2A}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={autopf}\X3VPN
DefaultGroupName={#AppName}
OutputDir=..\..\build\installer
OutputBaseFilename=X3VPN-Setup-{#AppVersion}-x64
SetupIconFile=..\runner\resources\app_icon.ico
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; App can Windows service + UAC (requireAdministrator) nen cai dat can admin.
PrivilegesRequired=admin
UninstallDisplayIcon={app}\X3VPN.exe
UninstallDisplayName={#AppName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; VC++ Redistributable (bat buoc de chay tren may trong sach khong co Visual Studio).
; build_windows.ps1 se tai ve thu muc redist\ neu chua co.
Source: "redist\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\X3VPN.exe"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\X3VPN.exe"; Tasks: desktopicon

[Run]
; Cai VC++ Runtime truoc, im phong khong dong ghep nua do.
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Visual C++ Runtime..."; Flags: waituntilterminated
Filename: "{app}\X3VPN.exe"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[Code]
// Dọn dẹp scheduled task + WireGuard service TRƯỚC khi Inno xóa file,
// vì binary service (wireguard_svc.exe, tunnel.dll, wireguard.dll) nằm
// trong thư mục cài và đang bị khóa khi service còn chạy.
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  ResultCode: Integer;
begin
  if CurUninstallStep = usAppMutex then
  begin
    Exec('schtasks.exe', '/Delete /TN {#AutoDisconnectTask} /F', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    Exec('schtasks.exe', '/Delete /TN {#StartAtLogonTask} /F', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    Exec('sc.exe', 'stop {#WireguardServiceName}', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
    Sleep(1000);
    Exec('sc.exe', 'delete {#WireguardServiceName}', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;
