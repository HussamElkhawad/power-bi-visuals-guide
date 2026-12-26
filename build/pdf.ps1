# Builds the PDF version (42 pages) from the lesson texts and images\charts. Needs Microsoft Edge. ASCII only.
# Arabic: pdf.ps1    English: pdf.ps1 -Lang en
param([ValidateSet('ar','en')][string]$Lang='ar')
$ErrorActionPreference='Stop'; $en=$Lang -eq 'en'; $sfx=if($en){'.en'}else{''}; $root=Split-Path $PSScriptRoot
$dir=if($en){'ltr'}else{'rtl'}; $side=if($en){'left'}else{'right'}; $name='Power BI Visuals Guide'+$(if($en){' - English'}else{' - Arabic'})
$me='https://www.linkedin.com/in/hussam-elkhawad/'
$les=[ordered]@{}; $cat=[ordered]@{}; $cur=''
foreach($l in [IO.File]::ReadAllLines("$PSScriptRoot\lessons$sfx.txt")){ if(!$l.Trim()){continue}
  if($l[0] -eq '#'){ $q=$l.Substring(1).Split('|'); $cat[$q[0]]=$q[1] }elseif($l[0] -eq '@'){ $q=$l.Substring(1).Split('|'); $cur=$q[0]; $les[$cur]=@{cat=$q[1];name=$q[2];ask=$q[3]} }else{ $q=$l.Split('|',2); $les[$cur][$q[0]]=$q[1] } }
$t=@{}; foreach($l in [IO.File]::ReadAllLines("$PSScriptRoot\labels$sfx.txt")){ if($l){ $q=$l.Split('|',2); $t[$q[0]]=$q[1] } }
function Esc($s){ $s.Replace('&','&amp;').Replace('<','&lt;').Replace('"','&quot;') }
$hue=@{compare='#2b8cff';parts='#ff7033';spread='#00b09b';time='#7a5cf0';kpi='#f0609e'}; $tint=@{compare='#eaf4ff';parts='#fff2ea';spread='#e8faf4';time='#f3efff';kpi='#fff0f6'}
$h=New-Object Text.StringBuilder
[void]$h.Append("<!DOCTYPE html><html lang='$Lang' dir='$dir'><head><meta charset='utf-8'><title>$($t.title)</title><style>
@page{size:1440px 810px;margin:0}*{box-sizing:border-box;margin:0;padding:0}a{color:inherit;text-decoration:none}
body{font-family:'Segoe UI',Tahoma,sans-serif;color:#22304f;-webkit-print-color-adjust:exact}
section{position:relative;width:1440px;height:810px;overflow:hidden;break-after:page}section:last-child{break-after:auto}
.head{position:absolute;left:24px;top:12px;direction:ltr}.head h2{font-size:27px}.head p{font-size:16px;color:#5a6885;direction:$dir;text-align:left}
.nav{position:absolute;right:24px;top:20px;direction:ltr;font-size:14px;color:#1a5fc4}.nav a{background:#fff;border:1px solid #bcd4f5;border-radius:8px;padding:8px 16px;margin-left:8px;display:inline-block}
.chart{position:absolute;left:24px;top:76px;width:980px;height:710px}
.les{position:absolute;left:1016px;top:76px;width:400px;height:710px;background:#fff;border:1px solid #dfe8f5;border-top:6px solid;border-radius:14px;padding:20px;display:flex;flex-direction:column;justify-content:space-between}
h3{font-size:15px;color:#1a5fc4;margin-bottom:4px;font-weight:600}.les p,.les li,.fd{font-size:15.5px;line-height:1.55;color:#3f4d6b}ol{padding-${side}:20px}.fd{display:flex;gap:8px}.fd b{color:#22304f;white-space:nowrap}.wr{background:#fff6e0;border-radius:10px;padding:10px 14px}
.idx{background:linear-gradient(120deg,#ffe3ef,#f2f9ff 35%,#f2f9ff 60%,#cfe9ff)}.grid{position:absolute;left:30px;right:30px;top:158px;display:grid;grid-template-columns:130px repeat(8,1fr);gap:12px 8px}
.cat{border-radius:16px;color:#fff;font-size:19px;font-weight:700;display:flex;align-items:center;justify-content:center;text-align:center;padding:8px;height:116px}
.card{background:#fff;border:1px solid #d5e4f8;border-top:5px solid;border-radius:14px;padding:10px 12px;height:116px;display:block}.card b{display:block;direction:ltr;text-align:$side;font-size:14.5px;line-height:1.25}.card span{display:block;font-size:13px;color:#3f4d6b;margin-top:6px;line-height:1.4}
.me{color:#1a5fc4;font-weight:600}.how{position:absolute;left:24px;right:24px;top:76px;height:710px;background:#fff;border-radius:14px;padding:24px 34px}.st{display:flex;gap:16px;align-items:center;padding:10px 0;border-bottom:1px solid #edf2fa;font-size:18px}.st i{flex:none;width:38px;height:38px;border-radius:50%;color:#fff;font-style:normal;font-weight:700;display:flex;align-items:center;justify-content:center}
</style></head><body><section class='idx' id='index'><div style='padding:26px 30px'><h1 style='font-size:40px;color:#1a5fc4'>$($t.title)</h1><p style='font-size:18px;color:#3f4d6b;margin-top:6px'>$(Esc $t.intro)</p></div><a class='me' style='position:absolute;top:40px;$(if($en){'right'}else{'left'}):30px;font-size:17px;background:#fff;border:1px solid #bcd4f5;border-radius:10px;padding:10px 18px' href='$me'>$(Esc $t.author)</a><div class='grid'>")
foreach($ck in $cat.Keys){ [void]$h.Append("<div class='cat' style='background:$($hue[$ck])'>$($cat[$ck])</div>")
  foreach($k in $les.Keys){ if($les[$k].cat -eq $ck){ [void]$h.Append("<a class='card' style='border-top-color:$($hue[$ck])' href='#$k'><b>$($les[$k].name)</b><span>$(Esc $les[$k].ask)</span></a>") } } }
[void]$h.Append('</div></section>')
foreach($k in $les.Keys){ $z=$les[$k]; $png="$root\images\charts\$k.png"; if(!(Test-Path $png)){ throw "missing chart image: $k" }
  $fl=($z.fields -split '#(?! )'|%{ $q=$_.Split(':',2); "<div class='fd'><b dir='auto'>$(Esc $q[0])</b><span>$(Esc $q[1].Trim())</span></div>" }) -join ''
  $sl=($z.steps -split '#(?! )'|%{ "<li>$(Esc $_)</li>" }) -join ''
  [void]$h.Append("<section id='$k' style='background:$($tint[$z.cat])'><div class='head'><h2>$($z.name)</h2><p>$(Esc $z.ask)</p></div><div class='nav'><a href='$me'>$(Esc $t.author)</a><a href='#index'>$($t.home)</a></div><img class='chart' src='$(([Uri]$png).AbsoluteUri)' alt='$($z.name)'><div class='les' style='border-top-color:$($hue[$z.cat])'><div><h3>$($t.what)</h3><p>$(Esc $z.what)</p></div><div><h3>$($t.when)</h3><p>$(Esc $z.when)</p></div><div><h3>$($t.fields)</h3>$fl</div><div><h3>$($t.steps)</h3><ol>$sl</ol></div><div class='wr'><h3>$($t.care)</h3><p>$(Esc $z.care)</p></div><div><h3>$($t.ideas)</h3><p>$(Esc $z.ideas)</p></div></div></section>") }
$c='#2b8cff','#ff7033','#00b09b','#f5a300','#f0609e','#2f9e2f'
[void]$h.Append("<section id='how' style='background:#eaf5ff'><div class='nav'><a href='#index'>$($t.home)</a></div><div class='how'><h1 style='font-size:28px;color:#1a5fc4;margin-bottom:8px'>$($t.howtitle)</h1>")
1..6|%{ [void]$h.Append("<div class='st'><i style='background:$($c[$_-1])'>$_</i><div>$(Esc $t["how$_"])</div></div>") }
[void]$h.Append("<h2 style='font-size:21px;color:#1a5fc4;margin:20px 0 6px'>$($t.credit)</h2>"); 1..3|%{ [void]$h.Append("<p style='font-size:16.5px;line-height:1.7;color:#3f4d6b'>$(Esc $t["credit$_"])</p>") }
[void]$h.Append("<p style='font-size:16.5px;line-height:1.7'><a class='me' href='$me'>$(Esc $t.credit4)</a></p></div></section></body></html>")
$tmp=Join-Path $env:TEMP "visuals-guide-pdf"; [void][IO.Directory]::CreateDirectory($tmp); $src="$tmp\$Lang.html"; [IO.File]::WriteAllText($src,$h.ToString(),(New-Object Text.UTF8Encoding $false))
$edge=@("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe","$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe")|?{Test-Path $_}|select -First 1
$out="$root\$name.pdf"
$p=Start-Process $edge -PassThru -WindowStyle Hidden -ArgumentList '--headless','--disable-gpu','--no-first-run','--no-pdf-header-footer',"--user-data-dir=`"$tmp\profile-$Lang`"","--print-to-pdf=`"$out`"","`"$(([Uri]$src).AbsoluteUri)`""
if(!$p.WaitForExit(60000)){ $p.Kill(); throw 'Edge took too long' }
"$out $((Get-Item $out).Length) bytes, pages $([regex]::Matches([Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($out)),'/Type\s*/Page\b').Count)"
