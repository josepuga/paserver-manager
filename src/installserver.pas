unit InstallServer;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  ExtCtrls, ComCtrls,  fphttpclient, opensslsockets, zstream, libtar, BaseUnix, DelphiVersion;

type

  { TFormInstallServer }

  TFormInstallServer = class(TForm)
    ButtonInstall: TButton;
    ButtonCancel: TButton;
    EditFinalPath: TEdit;
    EditScratchPath: TEdit;
    GroupBox1: TGroupBox;
    GroupBox2: TGroupBox;
		LabelWarningExists: TLabel;
    LabelInfoServerPath: TLabel;
    LabelInfoScratchPath: TLabel;
		ProgressBar1: TProgressBar;
		SelectDirectoryDialog1: TSelectDirectoryDialog;
    SpeedButtonFinalPath: TSpeedButton;
    SpeedButtonScratchPath: TSpeedButton;
		StaticTextProgress: TStaticText;
		StatusBar1: TStatusBar;
		procedure ButtonCancelClick(Sender: TObject);
  procedure ButtonInstallClick(Sender: TObject);
	procedure EditFinalPathChange(Sender: TObject);
	procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  procedure FormCreate(Sender: TObject);
		procedure FormShow(Sender: TObject);
		procedure SpeedButtonFinalPathClick(Sender: TObject);
		procedure SpeedButtonScratchPathClick(Sender: TObject);
  private
    var
      FDelphiVer : TDelphiVersion;
      FCancelDownload : boolean;
      FCancelExtract : boolean;
      FVersion : string;
      FProductVersion : string;
      FDestDir : string;
      FScratchDir : string;
    procedure SetProgress( Value: Int64);
    function DownloadFile(const Url, Dest: string): boolean;
    function ExtractTarGz(const FileName, Dest: string): boolean;
    procedure HTTPDataReceived(Sender: TObject;
      const ContentLength, CurrentPos: Int64); // DownloadFile Callback
    function TarRecToUnixMode(const E: TTarDirRec): TMode;
  public
    property Version : string read FVersion write FVersion;
    property ProductVersion : string read FProductVersion;
    property DestinationDir : string read FDestDir;
    property ScratchDir : string read FScratchDir;

  end;

var
  FormInstallServer: TFormInstallServer;

implementation


{$R *.lfm}

{ TFormInstallServer }

function TFormInstallServer.DownloadFile(const Url, Dest: string): boolean;
var
  Http: TFPHTTPClient;
  FS: TFileStream;
begin
   Result := False;
   Http := TFPHTTPClient.Create(nil);
   FS := nil;
   try
     Http.AllowRedirect := True;
     Http.OnDataReceived := @HTTPDataReceived; //TODO: As param

     FS := TFileStream.Create(Dest, fmCreate);
     HTTP.Get(Url, Fs);  // Except if error
     Result := (Http.ResponseStatusCode = 200);

   except
     on E: EAbort do // Cancel by the user
       if FileExists(Dest) then
         DeleteFile(Dest);

     on E: Exception do
       ShowMessage('Error downloading ' + Url + '. ' + E.Message);
	 end;

   FS.Free;
   Http.Free;
end;

function TFormInstallServer.ExtractTarGz(const FileName, Dest: string): boolean;
var
  GZ: TGZFileStream;
  Tar : TTarArchive;
  Entry: TTarDirRec;
  OutName: string;
begin
      GZ := nil;
      Tar := nil;
      Result := False;

      try
        ForceDirectories(Dest);

        GZ := TGZFileStream.Create(FileName, gzOpenRead);
        Tar := TTarArchive.Create(GZ);


        while Tar.FindNext(Entry) do
        begin
          if FCancelExtract then
            raise EAbort.Create('');

          if Pos('..', Entry.Name) > 0 then // Protect against malicious path I.E: ../../etc/passwd
            Continue;

          OutName := IncludeTrailingPathDelimiter(Dest) +
                 StringReplace(Entry.Name, '/', PathDelim, [rfReplaceAll]);

          // Directory if ends with '/'
          if (Entry.Name <> '') and (Entry.Name[Length(Entry.Name)] = '/') then
            ForceDirectories(ExcludeTrailingPathDelimiter(OutName))
          else
          begin
            ForceDirectories(ExtractFileDir(OutName));
            Tar.ReadFile(OutName);    // Extract to disk
            fpChmod(OutName, TarRecToUnixMode(Entry));    // Unix permissions
          end;
          Application.ProcessMessages;
				end;
        Result := True;
      except
        on E: EAbort do
          ; // Silent cancel

        on E: Exception do
          ShowMessage('Extract error: ' + E.Message);
			end;

      Tar.Free;
      GZ.Free;
end;

procedure TFormInstallServer.FormCreate(Sender: TObject);
begin
   FDelphiVer := TDelphiVersion.Create();

end;

procedure TFormInstallServer.ButtonInstallClick(Sender: TObject);
var
  TempFile : string;
  Url : string;
begin
   FCancelDownload := False;
   ButtonInstall.Enabled := False;
   ButtonCancel.Enabled := True;
   TempFile := GetTempFileName(GetTempDir, '');
   Url := FDelphiVer.GetUrlFromVersion(Self.Version);

   StatusBar1.SimpleText := 'Downloading...';

   // No need to ShowMessage for False, because those functions show exceptions if error
   if not DownloadFile(Url, TempFile) then
   begin
     ButtonInstall.Enabled := True;
     Exit();
	 end;

   StatusBar1.SimpleText := 'Extracting...';
   if ExtractTarGz(TempFile, EditFinalPath.Caption) then
   begin
     ShowMessage('PAServer for Delphi ' + FVersion + ' installed.');
     // Set DestDir only if success
     FDestDir := EditFinalPath.Text + '/PAServer-' + FProductVersion;
     FScratchDir := EditScratchPath.Text;
     Self.Close();
	 end;

   StatusBar1.SimpleText := '';
   ButtonInstall.Enabled := True;
   ButtonCancel.Enabled := False;

end;

procedure TFormInstallServer.EditFinalPathChange(Sender: TObject);
var
  Dir : string;
begin
   Dir := EditFinalPath.Text + '/PAServer-' + FProductVersion;
      if DirectoryExists(Dir) then
        LabelWarningExists.Caption := Format('Warning: %s already exists', [Dir])
      else
        LabelWarningExists.Caption := '';
end;

procedure TFormInstallServer.FormCloseQuery(Sender: TObject;
			var CanClose: Boolean);
begin
      // If Button is enable, a operation download/extract is running
      CanClose := not ButtonCancel.Enabled;
end;

procedure TFormInstallServer.ButtonCancelClick(Sender: TObject);
begin
      FCancelDownload := True;
      FCancelExtract := True;
      StatusBar1.SimpleText := '';
      ButtonCancel.Enabled := False;

end;

procedure TFormInstallServer.FormShow(Sender: TObject);
var
  InstallPath : string;
  PASubPath : string;
begin
   FProductVersion := FDelphiVer.GetProductVersion(FVersion);
   PASubPath := Format('/PAServer-%s', [FProductVersion]);
   LabelInfoServerPath.Caption := Format(LabelInfoServerPath.Caption, [FVersion, PASubPath]);

   // Install Path
   InstallPath := ExpandFileName('~');


   EditFinalPath.Text:= InstallPath;
   EditScratchPath.Text := '';


     // Hack for center screen
     Position := poMainFormCenter;

end;

procedure TFormInstallServer.SpeedButtonFinalPathClick(Sender: TObject);
var
  CurrentPath : string;
begin
  CurrentPath := EditFinalPath.Text;
  if not DirectoryExists(CurrentPath) then
    CurrentPath := ExpandFileName('~');

  with SelectDirectoryDialog1 do
    begin
      InitialDir:= CurrentPath;
      if Execute then
        EditFinalPath.Text := FileName;
    end;
end;

procedure TFormInstallServer.SpeedButtonScratchPathClick(Sender: TObject);
var
  CurrentPath : string;
begin
  CurrentPath := EditScratchPath.Text;
  if not DirectoryExists(CurrentPath) then
    CurrentPath := '';
  with SelectDirectoryDialog1 do
    begin
      InitialDir:= CurrentPath;
      if Execute then
        EditScratchPath.Text := FileName;
    end;
end;

procedure TFormInstallServer.SetProgress(Value : Int64);
var
  Percent : Integer;
begin
   ProgressBar1.Position := Value;
   Percent := Round((Value / ProgressBar1.Max) * 100);
   StaticTextProgress.Caption := Format('%d %%', [Percent]);
end;

// DownloadFile Callback
procedure TFormInstallServer.HTTPDataReceived(Sender: TObject;
			const ContentLength, CurrentPos: Int64);
begin
   if FCancelDownload then  // Btn Cancel pressed
     begin
      SetProgress(0);
      raise EAbort.Create('Download cancelled');
		 end;

   if ContentLength > 0 then
   begin
     ProgressBar1.Max := ContentLength;
     SetProgress(CurrentPos);
	 end;

   Application.ProcessMessages;
end;

// Snippet Copied from the Intenet.
// Requires BaseUnix for fpChmod + constants S_IRUSR, S_IXUSR, S_ISUID, ...
function TFormInstallServer.TarRecToUnixMode(const E: TTarDirRec): TMode;
begin
		  Result := 0;

		  // Basic Permissions
		  if tpReadByOwner    in E.Permissions then Result := Result or S_IRUSR;
		  if tpWriteByOwner   in E.Permissions then Result := Result or S_IWUSR;
		  if tpExecuteByOwner in E.Permissions then Result := Result or S_IXUSR;

		  if tpReadByGroup    in E.Permissions then Result := Result or S_IRGRP;
		  if tpWriteByGroup   in E.Permissions then Result := Result or S_IWGRP;
		  if tpExecuteByGroup in E.Permissions then Result := Result or S_IXGRP;

		  if tpReadByOther    in E.Permissions then Result := Result or S_IROTH;
		  if tpWriteByOther   in E.Permissions then Result := Result or S_IWOTH;
		  if tpExecuteByOther in E.Permissions then Result := Result or S_IXOTH;

		  // Specials (setuid/setgid/sticky)
		  if tmSetUid   in E.Mode then Result := Result or S_ISUID;
		  if tmSetGid   in E.Mode then Result := Result or S_ISGID;
		  if tmSaveText in E.Mode then Result := Result or S_ISVTX; // sticky :contentReference[oaicite:1]{index=1}
end;

end.

