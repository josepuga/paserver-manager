unit InteractiveProcess;

{$mode ObjFPC}{$H+}

interface

uses
      Classes, SysUtils, Process;

type
  TProcessStatus = (psStopped, psRunning, psPaused);
  TOnOutputEvent = procedure(const S: string) of object;

	{ TInteractiveProcess }

  TInteractiveProcess = class
  private
		FOnOutput: TOnOutputEvent;
    FP : TProcess;
    FExecPath, FPath : string;
    FOutBuf : string;
    FStatus : TProcessStatus;

    procedure SetArgs(const AArgs: array of string);

  public
      constructor Create(const ExecPath : string; const AArgs: array of string;
          OutputEvent: TOnOutputEvent = nil);
      destructor Destroy; override;

      procedure Start;
      procedure Pause;
      procedure Stop;

      procedure SendLine(const S: string);
      function GetStatus(): TProcessStatus;

      procedure Poll;
      procedure DrainOutput;

	end;

implementation

{ TInteractiveProcess }

constructor TInteractiveProcess.Create(const ExecPath : string; const AArgs: array of string;
                  OutputEvent: TOnOutputEvent);
begin
      inherited Create;
      FExecPath := ExecPath;
      FPath := ExtractFilePath(FExecPath);
      FOnOutput := OutputEvent;
      FStatus := psStopped;
      FP := TProcess.Create(nil);
      FP.Options := [poUsePipes, poStderrToOutput];
      SetArgs(AArgs);
end;

destructor TInteractiveProcess.Destroy;
begin
      Stop;
      FP.Free;
			inherited Destroy;
end;

procedure TInteractiveProcess.Start;
begin
      if FStatus = psRunning then exit;
      FP.Executable := FExecPath;
      FP.Execute;
      FStatus := psRunning;


end;

procedure TInteractiveProcess.Pause;
begin
      if FStatus <> psRunning then exit;
      //TODO: implement POSIX Signals
      FStatus := psPaused;
end;

procedure TInteractiveProcess.Stop;
begin
      if (FP <> nil) and FP.Running then  //TODO: Check if paused == Running
        FP.Terminate(0);
      FStatus := psStopped;

end;

procedure TInteractiveProcess.SendLine(const S: string);
var
  L: string;
begin
      if not FP.Running then Exit;

      L := S + LineEnding;
      FP.Input.WriteBuffer(Pointer(L)^, Length(L)); //Pointer(L)^  => L[1]
end;

function TInteractiveProcess.GetStatus: TProcessStatus;
begin
  Result := FStatus;
end;

procedure TInteractiveProcess.Poll;
begin
      if FStatus <> psRunning then exit;
      DrainOutput;

      if not FP.Running then
        FStatus := psStopped;
end;

procedure TInteractiveProcess.DrainOutput;
var
  Buffer: array[0..4095] of byte;
  ReadCount: integer;
  Chunk: string;
begin
      while FP.Output.NumBytesAvailable > 0 do
      begin
        ReadCount := FP.Output.Read(Buffer, SizeOf(Buffer));
        if ReadCount <= 0 then break;

        SetString(Chunk, PChar(@Buffer[0]), ReadCount);
        FOutBuf := FOutBuf + Chunk;

        if Assigned(FOnOutput) then
          FOnOutput(Chunk);
			end;
end;

procedure TInteractiveProcess.SetArgs(const AArgs: array of string);
var
  i : integer;
begin
      FP.Parameters.Clear;
      for i := Low(AArgs) to High(AArgs) do
        FP.Parameters.Add(AArgs[i]);
end;

end.                                S

