param([string]$Root=(Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class Sqlite {
  public delegate int Row(IntPtr ctx,int count,IntPtr vals,IntPtr cols);
  [DllImport("winsqlite3.dll",CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_open(string file,out IntPtr db);
  [DllImport("winsqlite3.dll",CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_exec(IntPtr db,string sql,Row cb,IntPtr ctx,out IntPtr err);
  [DllImport("winsqlite3.dll",CallingConvention=CallingConvention.Cdecl)] public static extern void sqlite3_free(IntPtr value);
  [DllImport("winsqlite3.dll",CallingConvention=CallingConvention.Cdecl)] public static extern int sqlite3_close(IntPtr db);
}
"@
$db=[IntPtr]::Zero
if([Sqlite]::sqlite3_open(':memory:',[ref]$db)){throw 'SQLite open failed'}
function Invoke-Sql([string]$Sql) {
  $result=[Collections.Generic.List[object]]::new()
  $callback=[Sqlite+Row]{
    param($ctx,$count,$vals,$cols)
    $row=[ordered]@{}
    for($i=0;$i -lt $count;$i++){
      $key=[Runtime.InteropServices.Marshal]::PtrToStringAnsi([Runtime.InteropServices.Marshal]::ReadIntPtr($cols,$i*[IntPtr]::Size))
      $val=[Runtime.InteropServices.Marshal]::PtrToStringAnsi([Runtime.InteropServices.Marshal]::ReadIntPtr($vals,$i*[IntPtr]::Size))
      $row[$key]=$val
    }
    $result.Add([pscustomobject]$row)
    return 0
  }
  $err=[IntPtr]::Zero
  if([Sqlite]::sqlite3_exec($db,$Sql,$callback,[IntPtr]::Zero,[ref]$err)){
    $message=[Runtime.InteropServices.Marshal]::PtrToStringAnsi($err)
    [Sqlite]::sqlite3_free($err)
    throw $message
  }
  $result.ToArray()
}
$tables=@{
  sales='month TEXT,region TEXT,channel TEXT,product TEXT,revenue_cents INTEGER,profit_cents INTEGER,orders INTEGER,PRIMARY KEY(month,region,channel,product)'
  leads='lead_id INTEGER PRIMARY KEY,signup_date TEXT,channel TEXT'
  events='lead_id INTEGER,event_type TEXT,event_date TEXT,PRIMARY KEY(lead_id,event_type,event_date)'
  crm_raw='row_id INTEGER PRIMARY KEY,lead_id INTEGER,team TEXT,stage TEXT,email TEXT,updated_at TEXT'
}
try {
  foreach($name in $tables.Keys){
    Invoke-Sql "CREATE TABLE $name ($($tables[$name]));"
    $data=Import-Csv (Join-Path $Root "data/$name.csv")
    $values=foreach($row in $data){
      '(' + (($row.PSObject.Properties | ForEach-Object { "'" + ([string]$_.Value).Replace("'","''") + "'" }) -join ',') + ')'
    }
    Invoke-Sql "INSERT INTO $name VALUES $($values -join ',');"
  }
  Get-ChildItem (Join-Path $Root 'sql/*.sql') | Sort-Object Name | ForEach-Object {Invoke-Sql (Get-Content -Raw $_.FullName)}
  $results=[ordered]@{}
  foreach($view in 'sales_monthly','sales_yoy','sales_drivers','funnel_lead','funnel_summary','paid_retention','crm_audit','crm_quality'){
    $results[$view]=@(Invoke-Sql "SELECT * FROM $view;")
  }
  $results | ConvertTo-Json -Depth 5
} finally {
  [void][Sqlite]::sqlite3_close($db)
}

