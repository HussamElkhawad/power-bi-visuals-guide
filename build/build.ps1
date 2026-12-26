# Builds the whole Power BI project (model, 42 pages) from model.ps1, lessons.txt, labels.txt and ..\deneb. ASCII only.
# Arabic: build.ps1    English: build.ps1 -Lang en
param([ValidateSet('ar','en')][string]$Lang='ar')
$ErrorActionPreference='Stop'; $en=$Lang -eq 'en'; $sfx=if($en){'.en'}else{''}
. "$PSScriptRoot\model.ps1"
$root=Split-Path $PSScriptRoot; $name='Power BI Visuals Guide'+$(if($en){' - English'}); $me='https://www.linkedin.com/in/hussam-elkhawad/'; $rep="$root\$name.Report"; $def="$rep\definition"; $sm="$root\$name.SemanticModel"; $as="$PSScriptRoot\assets"; $K='Guide Measures'
foreach($d in $def,"$sm\definition"){ if(Test-Path $d){ Remove-Item $d -Recurse -Force } }   # generated output of this script
# ---- json helpers ----
function Save($p,$o){ [void][IO.Directory]::CreateDirectory((Split-Path $p)); [IO.File]::WriteAllText($p,($o|ConvertTo-Json -Depth 60),$enc) }
function L($v){ @{expr=@{Literal=@{Value=$v}}} }
function S($v){ L ("'"+$v.Replace("'","''")+"'") }
function C($hex){ @{solid=@{color=(L "'$hex'")}} }
function P($h){ ,@(@{properties=$h}) }
function F($f){ $lab=$null; if($f -match '^(.*?)=(.*)$'){ $f=$matches[1]; $lab=$matches[2] }   # 'Table[Column]' or 'm:Measure', optional '=Label'
  if($f.StartsWith('m:')){ $n=$f.Substring(2); $r=@{field=@{Measure=@{Expression=@{SourceRef=@{Entity=$K}};Property=$n}};queryRef="$K.$n";nativeQueryRef=$n} }
  else{ [void]($f -match '^(.*?)\[(.*)\]$'); $t=$matches[1]; $n=$matches[2]; $r=@{field=@{Column=@{Expression=@{SourceRef=@{Entity=$t}};Property=$n}};queryRef="$t.$n";nativeQueryRef=$n;active=$true} }
  if($lab){ $r.displayName=$lab }; $r }
$ink='#22304f'; $ink2='#5a6885'; $b='#2b8cff'; $o='#ff7033'; $a='#00b09b'; $y='#f5a300'; $pk='#f0609e'; $gn='#2f9e2f'; $vi='#7a5cf0'; $gold='#ffc53d'
$script:pages=@(); $script:cur=''; $script:n=0
function Put($x,$y,$w,$h,$visual,$extra){ $script:n++; $id='{0}_{1:d2}' -f $script:cur,$script:n
  $q=[ordered]@{'$schema'='https://developer.microsoft.com/json-schemas/fabric/item/report/definition/visualContainer/2.14.0/schema.json';name=$id;position=@{x=$x;y=$y;z=$script:n*1000;width=$w;height=$h;tabOrder=$script:n*1000};visual=$visual}
  if($extra){ foreach($e in $extra.Keys){ $q[$e]=$extra[$e] } }; Save "$def\pages\$($script:cur)\visuals\$id\visual.json" $q }
function Bare($more=@{}){ $r=@{title=(P @{show=(L 'false')});background=(P @{show=(L 'false')});border=(P @{show=(L 'false')});padding=(P @{top=(L '0D');left=(L '0D');right=(L '0D');bottom=(L '0D')})}; foreach($q in $more.Keys){$r[$q]=$more[$q]}; $r }
function Cv($type,$title,$roles,$objs=@{},$x=24,$y=76,$w=980,$h=710){ $qs=@{}; foreach($q in $roles.Keys){ $qs[$q]=@{projections=@($roles[$q]|%{F $_})} }
  Put $x $y $w $h @{visualType=$type;query=@{queryState=$qs};objects=$objs;visualContainerObjects=@{title=(P @{show=(L 'true');text=(S $title)});general=(P @{altText=(S $title)})};drillFilterOtherVisuals=$true} }
function Html($x,$y,$w,$h,$m){ Put $x $y $w $h @{visualType=$HTM;query=@{queryState=@{content=@{projections=@(F "m:$m")}}};visualContainerObjects=(Bare);drillFilterOtherVisuals=$true} }
function Btn($x,$y,$w,$h,$to,$tip,$text){ $go=if($to -like 'https:*'){ @{show=(L 'true');type=(S 'WebUrl');webUrl=(S $to);tooltip=(S $tip)} }else{ @{show=(L 'true');type=(S 'PageNavigation');navigationSection=(S $to);tooltip=(S $tip)} }; $fd=if($text){'0D'}else{'100D'}
  $txt=if($text){ @(@{properties=@{show=(L 'true')}},@{properties=@{text=(S $text);fontSize=(L '11D');fontColor=(C '#1a5fc4');horizontalAlignment=(S 'center')};selector=@{id='default'}}) }else{ @(@{properties=@{show=(L 'false')};selector=@{id='default'}}) }
  Put $x $y $w $h @{visualType='actionButton';objects=@{icon=@(@{properties=@{show=(L 'false')};selector=@{id='default'}});text=@($txt)
    shape=@(@{properties=@{tileShape=(S 'rectangleRounded');rectangleRoundedCurve=(L '14L')};selector=@{id='default'}})
    fill=@(@{properties=@{show=(L 'true')}},@{properties=@{fillColor=(C '#ffffff');transparency=(L $fd)};selector=@{id='default'}},@{properties=@{fillColor=(C $gold);transparency=(L '80D')};selector=@{id='hover'}})
    outline=@(@{properties=@{show=(L 'true')}},@{properties=@{lineColor=(C '#bcd4f5');weight=(L '1D');transparency=(L $fd)};selector=@{id='default'}},@{properties=@{lineColor=(C $gold);weight=(L '3D');transparency=(L '0D')};selector=@{id='hover'}})}
    visualContainerObjects=(Bare @{visualLink=(P $go);general=(P @{altText=(S $tip)})});drillFilterOtherVisuals=$true} }
function Page($id,$nm,$color){ $script:cur=$id; $script:n=0; $script:pages+=$id
  Save "$def\pages\$id\page.json" ([ordered]@{'$schema'='https://developer.microsoft.com/json-schemas/fabric/item/report/definition/page/2.1.0/schema.json';name=$id;displayName=$nm;displayOption='FitToPage';height=810;width=1440;objects=@{background=(P @{color=(C $color);transparency=(L '0D')});outspace=(P @{color=(C $color);transparency=(L '0D')})}}) }
# ---- texts ----
$les=[ordered]@{}; $cat=[ordered]@{}; $cur=''
foreach($l in [IO.File]::ReadAllLines("$PSScriptRoot\lessons$sfx.txt")){ if(!$l.Trim()){continue}
  if($l[0] -eq '#'){ $q=$l.Substring(1).Split('|'); $cat[$q[0]]=$q[1] }elseif($l[0] -eq '@'){ $q=$l.Substring(1).Split('|'); $cur=$q[0]; $les[$cur]=@{cat=$q[1];name=$q[2];ask=$q[3];src=$q[4]} }else{ $q=$l.Split('|',2); $les[$cur][$q[0]]=$q[1] } }
$ar=@{}; foreach($l in [IO.File]::ReadAllLines("$PSScriptRoot\labels$sfx.txt")){ if($l){ $q=$l.Split('|',2); $ar[$q[0]]=$q[1] } }
function Esc($t){ $t.Replace('&','&amp;').Replace('<','&lt;').Replace('"','&quot;') }
$hue=@{compare=$b;parts=$o;spread=$a;time=$vi;kpi=$pk}; $tint=@{compare='#eaf4ff';parts='#fff2ea';spread='#e8faf4';time='#f3efff';kpi='#fff0f6'}
$dir=if($en){'ltr'}else{'rtl'}; $side=if($en){'left'}else{'right'}; $i0=if($en){170}else{1122}; $dx=if($en){156}else{-156}; $hx=if($en){30}else{1280}
$css="<style>*{box-sizing:border-box;margin:0;padding:0}html,body{background:transparent;overflow:hidden}.w{direction:$dir;text-align:$side;font-family:Segoe UI,Tahoma,sans-serif;color:#22304f;height:100vh;width:100%}.c{background:#fff;border:1px solid #dfe8f5;border-radius:14px;height:100%}"
$ms=[ordered]@{}
foreach($key in $les.Keys){ $z=$les[$key]; $c=$hue[$z.cat]
  $fl=($z.fields -split '#(?! )'|%{ $q=$_.Split(':',2); "<div class='fd'><b dir='auto'>$(Esc $q[0])</b><span>$(Esc $q[1].Trim())</span></div>" }) -join ''
  $sl=($z.steps -split '#(?! )'|%{ "<li>$(Esc $_)</li>" }) -join ''
  $ms["Lesson $key"]="`"$css.c{padding:20px;border-top:6px solid $c;display:flex;flex-direction:column;justify-content:space-between}h3{font-size:15px;color:#1a5fc4;margin-bottom:4px}p,li,.fd{font-size:15.5px;line-height:1.6;color:#3f4d6b;text-align:$side}ol{padding-${side}:20px}.fd{display:flex;gap:8px}.fd b{color:#22304f;white-space:nowrap}.wr{background:#fff6e0;border-radius:10px;padding:10px 14px}</style><div class='w'><div class='c'><div><h3>$($ar.what)</h3><p>$(Esc $z.what)</p></div><div><h3>$($ar.when)</h3><p>$(Esc $z.when)</p></div><div><h3>$($ar.fields)</h3>$fl</div><div><h3>$($ar.steps)</h3><ol>$sl</ol></div><div class='wr'><h3>$($ar.care)</h3><p>$(Esc $z.care)</p></div><div><h3>$($ar.ideas)</h3><p>$(Esc $z.ideas)</p></div></div></div>`""
  $ms["Head $key"]="`"$css.t{font-size:26px;font-weight:700;direction:ltr;text-align:left}.s{font-size:15px;color:#5a6885;direction:$dir;text-align:left}</style><div class='w'><div class='t'>$($z.name)</div><div class='s'>$(Esc $z.ask)</div></div>`"" }
$cards=''; $grid=@(); $r=0; $num=0
foreach($ck in $cat.Keys){ $i=0; $top=158+$r*128
  $cards+="<div class='h' style='top:${top}px;background:$($hue[$ck])'>$($cat[$ck])</div>"
  foreach($key in $les.Keys){ if($les[$key].cat -ne $ck){continue}; $x=$i0+$i*$dx; $num++; $grid+=@{id=$key;x=$x;y=$top}
    $cards+="<div class='k' style='left:${x}px;top:${top}px;border-top-color:$($hue[$ck])'><b>$($les[$key].name)</b><p>$(Esc $les[$key].ask)</p></div>"; $i++ }; $r++ }
$ms['Guide Index']="`"$css.r{position:relative;width:1440px;height:810px;background:radial-gradient(circle at 10% 0,#ffe3ef,transparent 36%),radial-gradient(circle at 92% 0,#bfe3ff,transparent 42%),#f2f9ff}.h{position:absolute;left:${hx}px;width:130px;height:116px;border-radius:16px;color:#fff;font-size:19px;font-weight:700;display:flex;align-items:center;justify-content:center;text-align:center;padding:8px}.k{position:absolute;width:148px;height:116px;border-radius:14px;padding:11px 12px;background:#fff;border:1px solid #d5e4f8;border-top:5px solid;box-shadow:0 5px 12px #2b6cc014}.k b{display:block;direction:ltr;text-align:$side;font-size:14.5px;line-height:1.25}.k p{font-size:13px;color:#3f4d6b;margin-top:7px;line-height:1.45}</style><div class='w r'><div style='position:absolute;${side}:30px;top:26px;width:1100px'><div style='font-size:40px;font-weight:700;color:#1a5fc4'>$($ar.title)</div><div style='font-size:18px;color:#3f4d6b;margin-top:8px'>$($ar.intro)</div></div>$cards</div>`""
$st=(1..6|%{ "<div style='display:flex;gap:16px;align-items:center;padding:11px 0;border-bottom:1px solid #edf2fa'><div style='flex:none;width:38px;height:38px;border-radius:50%;background:$(@($b,$o,$a,$y,$pk,$gn)[$_-1]);color:#fff;font-size:17px;font-weight:700;display:flex;align-items:center;justify-content:center'>$_</div><div style='font-size:18px'>$(Esc $ar["how$_"])</div></div>" }) -join ''
$cr=(1..4|%{ "<p style='font-size:16.5px;line-height:1.8;color:#3f4d6b'>$(Esc $ar["credit$_"])</p>" }) -join ''
$ms['Guide How']="`"$css.c{padding:24px 34px}</style><div class='w'><div class='c'><h1 style='font-size:28px;color:#1a5fc4;margin-bottom:8px'>$($ar.howtitle)</h1>$st<h2 style='font-size:21px;color:#1a5fc4;margin:22px 0 6px'>$($ar.credit)</h2>$cr</div></div>`""
$ms['Custom Card']="VAR p = MIN(1, [Target Met %]) VAR arc = FORMAT(p * 565, `"0`") RETURN `"$css.c{display:flex;flex-direction:column;align-items:center;justify-content:center;border:0;background:linear-gradient(140deg,#fff 40%,#ffe0ed)}</style><div class='w' style='direction:ltr'><div class='c'><svg width='300' height='300' viewBox='0 0 240 240'><circle cx='120' cy='120' r='90' fill='none' stroke='#e6edf7' stroke-width='22'/><circle cx='120' cy='120' r='90' fill='none' stroke='#f0609e' stroke-width='22' stroke-linecap='round' stroke-dasharray='`" & arc & `" 565' transform='rotate(-90 120 120)'/><text x='120' y='132' text-anchor='middle' font-size='38' font-weight='700' fill='#22304f'>`" & FORMAT([Target Met %], `"0%`") & `"</text></svg><div style='font-size:26px;font-weight:700;margin-top:14px'>Target met</div><div style='font-size:18px;color:#5a6885;margin-top:6px'>`" & FORMAT([Revenue K], `"#,0`") & `" of `" & FORMAT([Target K], `"#,0`") & `" thousand</div></div></div>`""
Write-Model $sm $ms
# ---- visuals ----
$HTM='htmlContent443BE3AD55E043BF878BED274D3A6865'; $DEN='deneb7E15AEF80B9E4D4F8E12924291ECE89A'
$id=@{tornado='TornadoChart1452517688218';bullet='BulletChart1443347686880';radar='RadarChart1446119667547';dot='DotPlot1442374105856';sunburst='Sunburst1445472000808';aster='AsterPlot1443303142064';mekko='MekkoChart1449744733038';sankey='sankey02300D1BE6F5427989F3DE31CCA9E0F32020';chord='ChordChart1444757060245';force='ForceGraph1449359463895';histogram='Histogram1445664487616';scatter='EnhancedScatterChart1443994985041';heatmap='TableHeatMap1443716069308';wordcloud='WordCloud1447959067750';stream='StreamGraph1446659696222';pulse='PulseChart1459209850231';linedot='LineDotChart1460463831201';gantt='Gantt1448688115699';tachometer='Tachometer1474636471549';multikpi='multiKpiEA8DA325489E436991F0E411F2D85FF3';dualkpi='PBI_CV_3C80B1F2_09AF_4123_8E99_C3CBC46B23E0';powerkpi='powerKPI462CE5C2666F4EC8A8BDD7E5587320A3';timeline='Timeline1447991079100';chiclet='ChicletSlicer1448559807354';textfilter='textFilter25A4896A83E0487089E2B90C9AE57C8A'}
$leg=(P @{show=(L 'true');position=(S 'Top');showTitle=(L 'false');labelColor=(C $ink2);fontSize=(L '10D')}); $mon='Calendar[Month Start]'
$rev='m:Revenue K=Revenue'; $lab10=(P @{show=(L 'true');fontSize=(L '11D');fill=(C $ink)})
function Pts($field,$map){ $pf=F $field; @(foreach($q in $map.Keys){ @{properties=@{fill=(C $map[$q])};selector=@{data=@(@{scopeId=@{Comparison=@{ComparisonKind=0;Left=$pf.field;Right=@{Literal=@{Value="'$q'"}}}}})}} }) }
$cc=[ordered]@{Electronics=$b;Home=$o;Sports=$a;Books=$y}
function Native($type,$title,$cat,$val,$x,$y,$w,$h){ $f=F $cat; $q=@{Category=@{projections=@($f)};Y=@{projections=@(F $val)}}
  Put $x $y $w $h @{visualType=$type;query=@{queryState=$q;sortDefinition=@{sort=@(@{field=$(if($cat -eq $mon){$f.field}else{(F $val).field});direction=$(if($cat -eq $mon){'Ascending'}else{'Descending'})})}};objects=@{categoryAxis=(P @{showAxisTitle=(L 'false')});valueAxis=(P @{showAxisTitle=(L 'false')});labels=(P @{show=(L "$(($cat -ne $mon).ToString().ToLower())")})};visualContainerObjects=@{title=(P @{show=(L 'true');text=(S $title)})};drillFilterOtherVisuals=$true} }
$cfg=[IO.File]::ReadAllText("$root\deneb\config.json")
function Deneb($key,$title,$fields){ Cv $DEN $title @{dataset=$fields} @{vega=(P @{provider=(S 'vegaLite');jsonSpec=(S ([IO.File]::ReadAllText("$root\deneb\$key.json")));jsonConfig=(S $cfg);renderMode=(S 'svg');enableTooltips=(L 'true')})} }
$vis=@{
 tornado={ Cv $id.tornado 'Revenue by product: 2024 and 2025 (thousand)' @{Category='Sales[Product]';Values=@('m:Revenue 2024 K=2024','m:Revenue 2025 K=2025')} @{legend=$leg;labels=(P @{show=(L 'true');insideFill=(C '#ffffff');outsideFill=(C $ink);fontSize=(L '11D')});categories=(P @{show=(L 'true');fill=(C $ink2);fontSize=(L '11D')});dataPoint=@(@{properties=@{fill=(C $o)};selector=@{metadata="$K.Revenue 2024 K"}},@{properties=@{fill=(C $b)};selector=@{metadata="$K.Revenue 2025 K"}})} }
 bullet={ Cv $id.bullet 'Share of target reached by region (mark = 100%)' @{Category='Sales[Region]';Value='m:Target Met %=Target met';TargetValue='m:Bullet Mark=Target';Minimum='m:Bullet Min=Min';Maximum='m:Bullet Max=Max'} @{syncAxis=(P @{syncAxis=(L 'true');showMainAxis=(L 'false')});general=(P @{barSize=(L '34D')});colors=(P @{bulletColor=(C $b);fill=(C $b);categoryColor=(L 'false')});dataPoint=(P @{fill=(C $b)});labels=(P @{show=(L 'true');labelColor=(C $ink2);fontSize=(L '12D');autoWidth=(L 'false');maxWidth=(L '110D')})} }
 radar={ Cv $id.radar 'Revenue and target by region (thousand)' @{Category='Sales[Region]';Y=@($rev,'m:Target K=Target')} @{legend=$leg} }
 dot={ Cv $id.dot 'Revenue by region (thousand)' @{Category='Sales[Region]';Values=$rev} @{labels=(P @{show=(L 'true');labelPrecision=(L '0L');labelDisplayUnits=(L '1D')})} }
 sunburst={ Cv $id.sunburst 'Revenue by category and product' @{Nodes=@('Sales[Category]','Sales[Product]');Values=$rev} @{group=(P @{showDataLabels=(L 'true');labelColor=(C '#ffffff')})+@(Pts 'Sales[Category]' $cc)} }
 aster={ Cv $id.aster 'Length = target met, width = revenue' @{Category='Sales[Region]';Y=@('m:Target Met %=Target met',$rev)} @{legend=$leg} }
 mekko={ Cv $id.mekko 'Category mix by region; column width = revenue' @{Category='Sales[Region]';Series='Sales[Category]';Y=$rev;Width=$rev} @{legend=$leg;dataPoint=@(Pts 'Sales[Category]' $cc)} }
 sankey={ Cv $id.sankey 'Revenue from category to channel' @{Source='Sales[Category]';Destination='Sales[Channel]';Weight=$rev} }
 chord={ Cv $id.chord 'Revenue links between regions and categories' @{Category='Sales[Region]';Series='Sales[Category]';Y=$rev} @{axis=(P @{show=(L 'false')});labels=(P @{show=(L 'true');color=(C $ink);fontSize=(L '12D')});chord=(P @{strokeColor=(C '#ffffff');strokeOpacity=(L '60D')})} }
 force={ Cv $id.force 'Clicks between the pages of a website' @{Source='Links[From Page]';Target='Links[To Page]';Weight='m:Clicks Total=Clicks'} }
 histogram={ Cv $id.histogram 'Customers by spend' @{Values='Customers[Spend]';Frequency='m:Customer Count=Customers'} }
 scatter={ Cv $id.scatter 'Visits and spend of each customer' @{Category='Customers[Customer]';Series='Customers[Segment]';X='m:Average Visits=Visits';Y='m:Average Spend=Spend'} @{legend=$leg} }
 heatmap={ Cv $id.heatmap 'Region scores out of 100' @{Category='Sales[Region]';Y=@('m:Margin Score=Margin','m:Target Score=Target met','m:Online Score=Online share','m:Store Score=Store share')} @{general=(P @{enableColorbrewer=(L 'false');gradientStart=(C '#fff3d6');gradientEnd=(C '#4fd0b8')});labels=(P @{show=(L 'true');fontSize=(L '12D');fill=(C $ink);autoContrast=(S 'Off')});xAxisLabels=(P @{show=(L 'true');fill=(C $ink2);fontSize=(L '11D')});yAxisLabels=(P @{show=(L 'true');fill=(C $ink2);fontSize=(L '11D')})} }
 wordcloud={ Cv $id.wordcloud 'Words in customer comments' @{Category='Words[Word]';Values='m:Mentions Total=Mentions'} @{general=(P @{isBrokenText=(L 'false');minFontSize=(L '20D');maxFontSize=(L '90D')});rotateText=(P @{show=(L 'false')});stopWords=(P @{show=(L 'false')})} }
 stream={ Cv $id.stream 'Revenue by category over time (thousand)' @{Category=$mon;Series='Sales[Category]';Y=$rev} @{legend=$leg;categoryAxis=(P @{show=(L 'true');showAxisTitle=(L 'false');labelColor=(C $ink2)});valueAxis=(P @{show=(L 'true');showAxisTitle=(L 'false');labelColor=(C $ink2)});streams=@(Pts 'Sales[Category]' $cc)} }
 pulse={ Cv $id.pulse 'Revenue by month (thousand)' @{Timestamp=$mon;Value=$rev;EventTitle='m:Peak Title=Event';EventDescription='m:Peak Text=Detail'} }
 linedot={ Cv $id.linedot 'Revenue by month (thousand)' @{Date=$mon;Values=$rev} @{misc=(P @{isAnimated=(L 'false')});dotoptions=(P @{dotSizeMin=(L '4D');dotSizeMax=(L '22D');color=(C $vi);percentile=(L '80D')});lineoptions=(P @{fill=(C '#cabffa');lineThickness=(L '2D')})} }
 gantt={ Cv $id.gantt 'Plan of an app launch' @{Task='Tasks[Task]';Legend='Tasks[Team]';StartDate='Tasks[Start]';EndDate='m:Task End=End';Completion='m:Task Progress=Progress'} @{general=(P @{groupTasks=(L 'false');barsRoundedCorners=(L 'true')});legend=$leg;taskLabels=(P @{show=(L 'true');fill=(C $ink);fontSize=(L '11D');width=(L '150D')});taskConfig=(P @{height=(L '36D')});taskResource=(P @{show=(L 'false')});dateType=(P @{type=(S 'Month');showTodayLine=(L 'false');axisTextColor=(C $ink2)})} }
 tachometer={ Cv $id.tachometer 'Share of target reached' @{Y='m:Target Met %=Target met'} @{axis=(P @{startAngle=(L '-110D');endAngle=(L '110D');startValue=(L '0D');endValue=(L '1.5D')});range1=(P @{rangeColor=(C '#dc3c3d');thickness=(L '44D');startValue=(L '0D')});range2=(P @{rangeColor=(C '#fbb315');thickness=(L '44D');startValue=(L '0.8D')});range3=(P @{rangeColor=(C $gn);thickness=(L '44D');startValue=(L '1D')});labels=(P @{show=(L 'true');color=(C $ink2);fontSize=(L '12D')});calloutValue=(P @{show=(L 'true');color=(C $ink);fontSize=(L '32D')});indicator=(P @{pointerColor=(C $ink);baseColor=(C $gold)})} }
 multikpi={ Cv $id.multikpi 'Monthly indicators' @{dateColumn=$mon;valueColumn=@($rev,'m:Profit K=Profit','m:Total Units=Units')} }
 dualkpi={ Cv $id.dualkpi 'Revenue above, profit below (thousand)' @{axis=$mon;topvalues=$rev;bottomvalues='m:Profit K=Profit'} @{dualKpiProperties=(P @{titleText=(S 'Revenue and profit')})} }
 powerkpi={ Cv $id.powerkpi 'Revenue and target by month (million)' @{Axis=$mon;Values=@('m:Revenue M=Revenue','m:Target M=Target')} }
 timeline={ Cv $id.timeline 'Drag to choose a period' @{Time='Calendar[Date]'} @{} 24 76 980 240; Native 'clusteredColumnChart' 'Revenue by month (thousand)' $mon $rev 24 328 980 458 }
 chiclet={ Cv $id.chiclet 'Click a category' @{Category='Sales[Category]'} @{general=(P @{orientation=(S 'Horizontal');columns=(L '4L');rows=(L '1L');multiselect=(L 'true')});header=(P @{show=(L 'false')});rows=(P @{fontColor=(C $ink);textSize=(L '14D');height=(L '70D');selectedColor=(C $gold);hoverColor=(C '#ffe0ed');unselectedColor=(C '#ffffff');outlineColor=(C '#f3b6d0');borderStyle=(S 'Rounded')})} 24 76 980 150; Native 'clusteredBarChart' 'Revenue by product (thousand)' 'Sales[Product]' $rev 24 238 980 548 }
 textfilter={ Cv $id.textfilter 'Search in product names' @{field='Sales[Product]'} @{} 24 76 980 120; Native 'clusteredBarChart' 'Matching products: revenue (thousand)' 'Sales[Product]' $rev 24 208 980 578 }
 html={ Cv $HTM 'A card written in DAX and HTML' @{content='m:Custom Card'} }
 lollipop={ Deneb 'lollipop' 'Products ranked by revenue' @('Sales[Product]',$rev) }
 dumbbell={ Deneb 'dumbbell' 'Revenue change from 2024 to 2025' @('Sales[Product]','m:Revenue 2024 K=Revenue 2024','m:Revenue 2025 K=Revenue 2025') }
 radialbar={ Deneb 'radialbar' 'Revenue by region (thousand)' @('Sales[Region]',$rev) }
 parallel={ Deneb 'parallel' 'Products compared on four measures' @('Sales[Product]','Sales[Category]',$rev,'m:Total Units=Units','m:Margin %=Margin','m:Target Met %=Target met') }
 waffle={ Deneb 'waffle' 'Share of revenue by category (1 square = 1%)' @('Sales[Category]',$rev) }
 waterfall={ Deneb 'waterfall' 'From the profit of 2024 to the profit of 2025' @('Bridge[Step]','Bridge[Order]','Bridge[Amount]','Bridge[Kind]') }
 boxplot={ Deneb 'boxplot' 'Spend by customer segment' @('Customers[Customer]','Customers[Segment]','Customers[Spend]') }
 violin={ Deneb 'violin' 'Satisfaction by customer segment' @('Customers[Customer]','Customers[Segment]','Customers[Satisfaction]') }
 beeswarm={ Deneb 'beeswarm' 'Every customer by spend' @('Customers[Customer]','Customers[Segment]','Customers[Spend]') }
 punchcard={ Deneb 'punchcard' 'Visits by weekday and hour' @('Hours[Weekday]','Hours[Day No]','Hours[Hour]','Hours[Visits]') }
 ridgeline={ Deneb 'ridgeline' 'Visits during the day, by weekday' @('Hours[Weekday]','Hours[Day No]','Hours[Hour]','Hours[Visits]') }
 calendar={ Deneb 'calendar' 'Visitors per day in 2025' @('Daily[Day]','Daily[Visitors]') }
 slope={ Deneb 'slope' 'Revenue by region: 2024 to 2025 (thousand)' @('Sales[Region]','Calendar[Year]',$rev) }
 bump={ Deneb 'bump' 'Region rank by quarter' @('Sales[Region]','Calendar[Quarter]',$rev) } }
# ---- pages ----
Page 'index' 'Start' '#eaf5ff'; Html 0 0 1440 810 'Guide Index'; foreach($q in $grid){ Btn $q.x $q.y 148 116 $q.id "Open $($les[$q.id].name)" }; $bx=if($en){1190}else{30}; Btn $bx 34 220 44 'how' 'How to add a visual' $ar.how; Btn $bx 90 220 44 $me 'Hussam Elkhawad on LinkedIn' $ar.author
$nx=if($en){1100}else{1316}; $keys=@($les.Keys); $ord=@($grid|%{$_.id})
for($i=0;$i -lt $ord.Count;$i++){ $key=$ord[$i]; Page $key $les[$key].name $tint[$les[$key].cat]
  Html 24 10 640 62 "Head $key"; Btn 862 18 230 40 $me 'Hussam Elkhawad on LinkedIn' $ar.author; Btn $nx 18 100 40 'index' 'Index' $ar.home; Btn 1208 18 100 40 $(if($i){$ord[$i-1]}else{'index'}) 'Previous' $ar.prev; Btn (2416-$nx) 18 100 40 $(if($i -lt 39){$ord[$i+1]}else{'how'}) 'Next' $ar.next
  & $vis[$key]; Html 1016 76 400 710 "Lesson $key" }
Page 'how' 'How to add' '#eaf5ff'; Btn 862 18 230 40 $me 'Hussam Elkhawad on LinkedIn' $ar.author; Btn 1316 18 100 40 'index' 'Index' $ar.home; Html 24 76 1392 710 'Guide How'
Save "$def\pages\pages.json" ([ordered]@{'$schema'='https://developer.microsoft.com/json-schemas/fabric/item/report/definition/pagesMetadata/1.0.0/schema.json';pageOrder=$script:pages;activePageName='index'})
$r=[IO.File]::ReadAllText("$as\report.json")|ConvertFrom-Json; $r|Add-Member -Force NoteProperty publicCustomVisuals @(@($HTM,$DEN)+@($id.Values|sort)); Save "$def\report.json" $r
Copy-Item "$as\version.json" "$def\version.json" -Force
[void][IO.Directory]::CreateDirectory("$rep\StaticResources\SharedResources\BaseThemes"); [void][IO.Directory]::CreateDirectory("$rep\StaticResources\RegisteredResources")
Copy-Item "$as\CY24SU10.json" "$rep\StaticResources\SharedResources\BaseThemes" -Force; Copy-Item "$as\VisualsGuide.json" "$rep\StaticResources\RegisteredResources" -Force
Save "$rep\definition.pbir" ([ordered]@{version='4.0';datasetReference=@{byPath=@{path="../$name.SemanticModel"}}})
foreach($q in @($rep,'Report'),@($sm,'SemanticModel')){ Save "$($q[0])\.platform" ([ordered]@{'$schema'='https://developer.microsoft.com/json-schemas/fabric/gitIntegration/platformProperties/2.0.0/schema.json';metadata=@{type=$q[1];displayName=$name};config=@{version='2.0';logicalId=(Tag ($q[1]+$sfx))}}) }
Save "$root\$name.pbip" ([ordered]@{version='1.0';artifacts=@(@{report=@{path="$name.Report"}});settings=@{enableAutoRecovery=$true}})
"pages $($script:pages.Count), lessons $($les.Count), visuals $($vis.Count), index length $($ms['Guide Index'].Length)"
