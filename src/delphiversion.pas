unit DelphiVersion;

{$mode ObjFPC}{$H+}

{ A simply class to manage the Product Versions and the donwload urls}


interface
uses
  Classes, SysUtils, fgl;

const
  // I.E: http://altd.embarcadero.com/releases/studio/23.0/120/LinuxPAServer23.0.tar.gz
  URL_TEMPLATE = 'http://altd.embarcadero.com/releases/studio/%s/%s/LinuxPAServer%s.tar.gz';

type
  TStringMap = specialize TFPGMap<string,string>;
  TDelphiVersion = class
  private
    VMap : TStringMap;
    function VersionExists(const Ver: string): boolean;
  public
    constructor Create;
    function GetUrlFromVersion(const Ver: string): string;
    function GetProductVersion(const DelphiVer: string): string;
    function GetVersions(): TStringList;
  end;




implementation

constructor TDelphiVersion.Create;
begin
  VMAP := TStringMap.Create();
  //VMap['10.4'] := '21.0'; // Only a Path! http://altd.embarcadero.com/releases/studio/21.0/PAServer/LinuxPAServer21.0.tar.gz'
  //VMap['10.4.1'] := '21.0'; // Only a Path! https://altd.embarcadero.com/releases/studio/21.0/1/PAServer/LinuxPAServer21.0.tar.gz
  //VMap['11.0'] := '22.0'; // Not found.
  //VMap['11.1'] := '22.0'; // Only a Path!
  VMap['11.2'] := '22.0';
  VMap['11.3'] := '22.0';
  VMap['12.0'] := '23.0';
  VMap['12.1'] := '23.0';
  VMap['12.2'] := '23.0';
  VMap['12.3'] := '23.0';
  VMap['13.0'] := '37.0';
  //VMap['13.1'] := '37.0'; // Future?

end;

function TDelphiVersion.GetUrlFromVersion(const Ver: string): string;
var
  ProductVer : string;
  RawDelphiVer : string; // Without "." "12.0" ---> "120"
begin
  if not VersionExists(Ver) then
     exit('');

  ProductVer := GetProductVersion(Ver);
  RawDelphiVer :=  Ver.Replace('.','');
  Result := Format(URL_TEMPLATE, [ProductVer, RawDelphiVer, ProductVer]);
end;

function TDelphiVersion.GetProductVersion(const DelphiVer: string): string;
begin
  Result := '';
  if VersionExists(DelphiVer) then
     Result := VMap[DelphiVer];
end;

function TDelphiVersion.VersionExists(const Ver: string): boolean;
begin
  Result := VMap.IndexOf(Ver) > -1;
end;

function TDelphiVersion.GetVersions(): TStringList;
var
  i: integer;
begin
  Result := TStringList.Create();
  for i := VMap.Count-1 downto 0 do // Reversed order!
      Result.Add(VMap.Keys[i]);
end;

end.

