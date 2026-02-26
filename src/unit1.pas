unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  Buttons, MaskEdit, ExtCtrls, ComCtrls, Menus, SpinEx,
  JSONConf, DelphiVersion, InteractiveProcess, GetIPAddress;

const
  DEFAULT_PORT = 64211;

{$I version.inc}

type

  { TForm1 }

  TForm1 = class(TForm)
    ButtonSavePasswordToFile: TButton;
    ButtonResetPort: TButton;
    ButtonInstallVersion: TButton;
    ComboBoxProfiles: TComboBox;
    EditServerPath: TEdit;
    EditScratchPath: TEdit;
    EditPassword: TEdit;
    EditFilePassword: TEdit;
    GroupBoxPassword: TGroupBox;
    GroupBoxPath: TGroupBox;
    GroupBoxPort: TGroupBox;
    GroupBoxProfiles: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    LabelServerStatus: TLabel;
    RadioBtnUsePassword: TRadioButton;
    RadioBtnUseFilePassword: TRadioButton;
		SaveDialog1: TSaveDialog;
		SelectDirectoryDialog1: TSelectDirectoryDialog;
    SpeedButtonFilePassword: TSpeedButton;
		SpeedButtonScrathPath: TSpeedButton;
		SpeedButtonServerPath: TSpeedButton;
    SpinEditExPort: TSpinEditEx;
    StaticTextServerStatus: TStaticText;
    ToolBar1: TToolBar;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    ToolButtonAbout: TToolButton;
    ToolButtonStart: TToolButton;
    ToolButtonStop: TToolButton;
    ToolButton4: TToolButton;
		procedure ButtonInstallVersionClick(Sender: TObject);
    procedure ButtonResetPortClick(Sender: TObject);
    procedure ComboBoxProfilesChange(Sender: TObject);
		procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
		procedure SpeedButtonFilePasswordClick(Sender: TObject);
		procedure SpeedButtonScrathPathClick(Sender: TObject);
		procedure SpeedButtonServerPathClick(Sender: TObject);
                procedure ToolButtonAboutClick(Sender: TObject);
    procedure ToolButtonStartClick(Sender: TObject);
    procedure ToolButtonStopClick(Sender: TObject);
  private
    var
      FDelphiVer : TDelphiVersion;
      FConfig: TJSONConfig;
      FPAServer: TInteractiveProcess; // I'm not using interactive at the moment...
      FMyIP: string; // Used to show the local IP in the server status label.
    procedure CreateConfig;
    procedure SaveConfigVersion(V: string);
    procedure LoadConfigVersion(V: string);
    procedure SetControlsEnabled(enable: Boolean);
  public

  end;

var
  Form1: TForm1;

implementation
uses InstallServer;

{$R *.lfm}

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
var
  v : string;
begin
  CreateConfig();

  FDelphiVer := TDelphiVersion.Create();
  FPAServer := nil; //Will be created at "Play"

   // Profiles (versions)
  ComboBoxProfiles.Items.Clear();
  for v in FDelphiVer.GetVersions() do
  begin
       ComboBoxProfiles.Items.Add(v);
  end;
  ComboBoxProfiles.ItemIndex := 0;
  ComboBoxProfiles.Tag := 0; // This will be the "old index" to save FConfig onChange

  // Password
  EditPassword.Text := '';
  EditFilePassword.Text := '';
  RadioBtnUsePassword.Checked := true;

  // Paths
  EditServerPath.Text := '';
  EditScratchPath.Text := '';

  // Local Ip (informative)
  FMyIP := GetInternalIP();

end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  FConfig.Free;
end;

procedure TForm1.CreateConfig;
begin
  FConfig := TJSONConfig.Create(nil);
  FConfig.Filename := GetAppConfigFile(False);
end;

procedure TForm1.SaveConfigVersion(V: string);
var
  UseFilePassword : boolean;
begin
  with FConfig do
    begin
      SetValue(V + '/server_path', EditServerPath.Text);
      SetValue(V + '/scrath_path', EditScratchPath.Text);

      SetValue(V + '/port', SpinEditExPort.Value);
      SetValue(V + '/password', EditPassword.Text);
      SetValue(V + '/file_password', EditFilePassword.Text);
      UseFilePassword := (EditFilePassword.Text <> '') and RadioBtnUseFilePassword.Checked;
      SetValue(V + '/use_file_password', UseFilePassword);

      Flush();
    end;
end;

procedure TForm1.LoadConfigVersion(V: string);
begin
  with FConfig do
    begin
      EditServerPath.Text := GetValue(V + '/server_path', '');
      EditScratchPath.Text := GetValue(V + '/scrath_path', '');

      SpinEditExPort.Value := GetValue( V + '/port', DEFAULT_PORT);
      EditPassword.Text := GetValue(V + '/password', '');
      EditFilePassword.Text := GetValue(V + '/file_password', '');
      if GetValue(V + '/use_file_password', false) then
        RadioBtnUseFilePassword.Checked := true;
    end;
end;

procedure TForm1.ButtonResetPortClick(Sender: TObject);
begin
  SpinEditExPort.Value:= DEFAULT_PORT;
end;

procedure TForm1.ButtonInstallVersionClick(Sender: TObject);
var
  Frm: TFormInstallServer;
begin
  Frm := TFormInstallServer.Create(Self);
  try
    Frm.Version := ComboBoxProfiles.Text;
    Frm.ShowModal();

    if Frm.DestinationDir <> '' then EditServerPath.Text := Frm.DestinationDir;
    if Frm.ScratchDir <> '' then EditScratchPath.Text := Frm.ScratchDir;
	finally
    Frm.free;
	end;

end;

procedure TForm1.ComboBoxProfilesChange(Sender: TObject);
var
  OldIndex : integer;
  NewIndex : integer;
  V : string;
begin
  // The first time (form create) OldIndex and NewIndex are the same, we cannot save
  OldIndex := ComboBoxProfiles.Tag;
  NewIndex := ComboBoxProfiles.ItemIndex;
  if (OldIndex <> NewIndex) then
  begin
    // Save the last version
    V := ComboBoxProfiles.Items[OldIndex];
    SaveConfigVersion(V);
  end;

  // Load the new select version
  V := ComboBoxProfiles.Text;
  LoadConfigVersion(V);

  ComboBoxProfiles.Tag := NewIndex; // Tag = OldIndex
end;

procedure TForm1.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
      SaveConfigVersion(ComboBoxProfiles.Text);
      if Assigned(FPAServer) then begin
        FPAServer.Stop;
        FPAServer.Destroy;
			end;
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  SaveDialog1.InitialDir := ExpandFileName('~');

  // Must be in OnShow to work the first time.
  ComboBoxProfilesChange(Sender);

end;

procedure TForm1.SpeedButtonFilePasswordClick(Sender: TObject);
begin
      if SaveDialog1.Execute then begin
        EditFilePassword.Text := SaveDialog1.FileName;
        RadioBtnUseFilePassword.Checked := true;
			end;
end;

procedure TForm1.SpeedButtonScrathPathClick(Sender: TObject);
var
  CurrentPath, DefaultScrathDir: string;
begin
  CurrentPath := '';
  DefaultScrathDir := ConcatPaths([ExpandFileName('~'), 'PAServer/scratch-dir']);

  if DirectoryExists(EditScratchPath.Text) then
    CurrentPath := EditScratchPath.Text
  else if DirectoryExists(DefaultScrathDir) then
    CurrentPath := DefaultScrathDir;

  with SelectDirectoryDialog1 do
    begin
      InitialDir:= CurrentPath;
      if Execute then
        EditScratchPath.Text := FileName;
    end;
end;

procedure TForm1.SpeedButtonServerPathClick(Sender: TObject);
var
  CurrentPath : string;
begin
  CurrentPath := EditServerPath.Text;
  if not DirectoryExists(CurrentPath) then
    CurrentPath := ExpandFileName('~');

  with SelectDirectoryDialog1 do
    begin
      InitialDir:= CurrentPath;
      if Execute then
        EditServerPath.Text := FileName;
    end;
end;

procedure TForm1.ToolButtonAboutClick(Sender: TObject);
var
  Msg : string;
begin
  Msg :=
  'PAServer Manager. A GUI for PAServer for Linux.' + LineEnding +
  'v' + APP_VERSION + LineEnding +
  'By José Puga 2026. jose@puga.dev' + LineEnding +
  'Under GPL3 License.';
  MessageDlg(Self.Caption, Msg, mtInformation, [mbOK], 0)
end;

procedure TForm1.ToolButtonStartClick(Sender: TObject);
var
  ServerPath : string;
  AArgs : array of string;
begin
  if Assigned(FPAServer) then exit; // The object should not exist!!!

  AArgs := [
    '-port=' + IntToStr(SpinEditExPort.Value),
    '-password=' + EditPassword.Text,
    '-scratchdir=' + EditScratchPath.Text
    ];
  ServerPath := ConcatPaths([EditServerPath.Text, 'paserver']);
  FPAServer := TInteractiveProcess.Create(ServerPath, AArgs, nil); // No callback
  FPAServer.Start;

  SetControlsEnabled(false);
  ToolButtonStart.Enabled := false;
  ToolButtonStop.Enabled := true;
  if FPAServer.GetStatus() = psRunning then
    StaticTextServerStatus.Caption := 'Running @ ' + FMyIP
  else
    StaticTextServerStatus.Caption := 'Stopped';
end;

procedure TForm1.ToolButtonStopClick(Sender: TObject);
begin
  if not Assigned(FPAServer) then exit; // The object should exist!!!
  FPAServer.Stop;

  SetControlsEnabled(true);
  ToolButtonStart.Enabled := true;
  ToolButtonStop.Enabled := false;
  if FPAServer.GetStatus() = psStopped then
    StaticTextServerStatus.Caption := 'Stopped'
  else
    StaticTextServerStatus.Caption := 'Error!'; //TODO: More explicit message
  FPAServer.Destroy;
  FPAServer := nil;
end;

procedure TForm1.SetControlsEnabled(enable: Boolean);
begin
     GroupBoxProfiles.Enabled := enable;
     GroupBoxPassword.Enabled := enable;
     GroupBoxPath.Enabled := enable;
     GroupBoxPort.Enabled := enable;
end;

end.

