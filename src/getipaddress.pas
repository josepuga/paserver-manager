unit GetIpAddress;

// Code extracted from https://forum.lazarus.freepascal.org/index.php?topic=65309.0

{$mode ObjFPC}{$H+}
interface
procedure GetIPAddr(var buf: array of char; const len: longint);
function GetInternalIP: string;

implementation
uses
  SysUtils, Sockets;
procedure GetIPAddr(var buf: array of char; const len: longint);
const
  CN_GDNS_ADDR = '127.0.0.1';
  CN_GDNS_PORT = 53;
var
  s: string;
  sock: longint;
  HostAddr: TSockAddr;
  l: integer;
  IPAddr: TInetSockAddr;
begin
  Assert(len >= 16);
  sock := fpsocket(AF_INET, SOCK_DGRAM, 0);
  assert(sock <> -1);
  IPAddr.sin_family := AF_INET;
  IPAddr.sin_port := htons(CN_GDNS_PORT);
  IPAddr.sin_addr.s_addr := StrToHostAddr(CN_GDNS_ADDR).s_addr;
  if (fpConnect(sock, @IPAddr, SizeOf(IPAddr)) <> 0) then exit;
  try
    l := SizeOf(HostAddr);
    if (fpgetsockname(sock, @HostAddr, @l) = 0) then
    begin
      s := NetAddrToStr(HostAddr.sin_addr);
      StrPCopy(PChar(Buf), s);
    end;
  finally
    if (CloseSocket(sock) <> 0) then;
  end;
end;

function GetInternalIP: string;
var
  IPStr: array[0..30] of char;
begin
  GetIPAddr(IPStr, SizeOf(IPStr));
  Result := IPStr;
end;
end.
