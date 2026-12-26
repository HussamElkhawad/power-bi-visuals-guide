# Writes the semantic model. Every number is invented by the formulas below: no real data, no external source. ASCII only.
$enc=New-Object Text.UTF8Encoding $false
function Tag($s){ $h=[Security.Cryptography.MD5]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes("visualsguide|$s")); ([guid]::new($h)).ToString() }
function Q($n){ if($n -match '^[A-Za-z]+$'){$n}else{"'$n'"} }
$rnd='Rnd = (n as number) as number => let x = Number.Sin(n * 12.9898 + 78.233) * 43758.5453 in x - Number.RoundDown(x),'
$tables=[ordered]@{}
$tables['Calendar']=@{cols='Date:d,Year:i,Month Start:d,Quarter:s';m=@'
let
    Days = List.Dates(#date(2023, 1, 1), Duration.Days(#date(2025, 12, 31) - #date(2023, 1, 1)) + 1, #duration(1, 0, 0, 0)),
    T = Table.FromList(Days, Splitter.SplitByNothing(), type table [Date = date]),
    Y = Table.AddColumn(T, "Year", each Date.Year([Date]), Int64.Type),
    M = Table.AddColumn(Y, "Month Start", each Date.StartOfMonth([Date]), type date),
    R = Table.AddColumn(M, "Quarter", each Text.From(Date.Year([Date])) & " Q" & Text.From(Date.QuarterOfYear([Date])), type text)
in
    R
'@}
$tables['Sales']=@{cols='Date:d,Region:s,Category:s,Product:s,Channel:s,Units:i,Revenue:n,Cost:n,Target:n';m=@'
let
    RND
    Products = {{"Electronics","Headphones",60,95},{"Electronics","Smart Watch",140,48},{"Electronics","Speaker",85,55},{"Home","Coffee Maker",75,62},{"Home","Desk Lamp",32,88},{"Home","Air Purifier",160,26},{"Sports","Yoga Mat",24,120},{"Sports","Running Shoes",92,66},{"Sports","Water Bottle",15,170},{"Books","Cookbook",28,70},{"Books","Travel Guide",22,58},{"Books","Notebook",9,210}},
    Regions = {{"North",1.0},{"South",0.8},{"East",1.15},{"West",0.90},{"Central",0.88}},
    Channels = {{"Online",0.45,0.012},{"Store",0.40,-0.004},{"Partner",0.15,0.002}},
    Rows = List.Combine(List.Transform({0..35}, (m) => List.Combine(List.Transform({0..4}, (r) => List.Combine(List.Transform({0..11}, (p) => List.Transform({0..2}, (c) =>
        let
            k = m * 180 + r * 36 + p * 3 + c + 1,
            pr = Products{p}, re = Regions{r}, ch = Channels{c},
            season = 1 + 0.22 * Number.Sin((m + p) * 0.5236) + (if Number.Mod(m, 12) = 10 then 0.35 else 0),
            local = 1 + 0.24 * Number.Sin(m / 4 + r * 1.7),
            mix = 0.6 + 0.8 * Rnd(r * 31 + Number.RoundDown(p / 3) * 7 + 500), plan = mix * pr{3} * re{1} * ch{1} * (1 + ch{2} * m) * (1 + 0.010 * m),
            units = Number.Round(plan * season * local * (0.80 + 0.40 * Rnd(k)), 0),
            revenue = units * pr{2},
            cost = revenue * (0.52 + 0.20 * Rnd(p * 7 + 3) + 0.05 * Rnd(k + 9000)),
            target = plan * pr{2} * (1 + 0.22 * Number.Sin((m + p) * 0.5236)) * (0.94 + 0.12 * Rnd(r * 5 + 11))
        in {Date.AddDays(Date.AddMonths(#date(2023, 1, 1), m), Number.RoundDown(27 * Rnd(k + 5000))), re{0}, pr{0}, pr{1}, ch{0}, units, Number.Round(revenue, 2), Number.Round(cost, 2), Number.Round(target, 2)}))))))),
    T = Table.FromRows(Rows, type table [Date = date, Region = text, Category = text, Product = text, Channel = text, Units = Int64.Type, Revenue = number, Cost = number, Target = number])
in
    T
'@}
$tables['Customers']=@{cols='Customer:s,Segment:s,Spend:n,Visits:i,Satisfaction:n';m=@'
let
    RND
    Seg = {{"New",120,45},{"Regular",230,70},{"Loyal",350,90},{"VIP",520,120}},
    Rows = List.Transform({1..240}, (i) =>
        let s = Seg{Number.Mod(i, 4)}, z = (Rnd(i) + Rnd(i + 300) + Rnd(i + 600) + Rnd(i + 900)) - 2,
            spend = List.Max({15, s{1} + s{2} * z * 1.6})
        in {"Customer " & Text.PadStart(Text.From(i), 3, "0"), s{0}, Number.Round(spend, 1), Number.Round(2 + spend / 28 + 6 * Rnd(i + 1200), 0), Number.Round(List.Min({10, 5 + Number.Mod(i, 4) * 0.9 + 2.4 * ((Rnd(i + 1500) + Rnd(i + 1800)) - 1)}), 1)}),
    T = Table.FromRows(Rows, type table [Customer = text, Segment = text, Spend = number, Visits = Int64.Type, Satisfaction = number])
in
    T
'@}
$tables['Daily']=@{cols='Day:d,Visitors:i';m=@'
let
    RND
    Rows = List.Transform({0..364}, (i) => let d = Date.AddDays(#date(2025, 1, 1), i), w = Date.DayOfWeek(d, Day.Sunday)
        in {d, Number.Round(260 + 90 * Number.Sin(i / 58) + (if w >= 5 then 120 else 0) + 110 * Rnd(i + 1), 0)}),
    T = Table.FromRows(Rows, type table [Day = date, Visitors = Int64.Type])
in
    T
'@}
$tables['Hours']=@{cols='Weekday:s,Day No:i,Hour:i,Visits:i';m=@'
let
    RND
    Names = {"Sun","Mon","Tue","Wed","Thu","Fri","Sat"},
    Rows = List.Combine(List.Transform({0..6}, (d) => List.Transform({8..22}, (h) =>
        let a = Number.Exp(-Number.Power(h - 12 - d * 0.25, 2) / 5), b = Number.Exp(-Number.Power(h - 19 + d * 0.2, 2) / 4)
        in {Names{d}, d + 1, h, Number.Round(12 + 90 * a + (60 + d * 12) * b + 14 * Rnd(d * 15 + h), 0)}))),
    T = Table.FromRows(Rows, type table [Weekday = text, Day No = Int64.Type, Hour = Int64.Type, Visits = Int64.Type])
in
    T
'@}
$tables['Tasks']=@{cols='Task:s,Team:s,Start:d,End:d,Progress:n';m=@'
let
    T = #table(type table [Task = text, Team = text, Start = date, End = date, Progress = number], {
        {"Market research","Marketing",#date(2025,1,6),#date(2025,2,14),1},{"Requirements","Product",#date(2025,1,20),#date(2025,2,28),1},{"Wireframes","Design",#date(2025,2,10),#date(2025,3,21),1},
        {"Visual design","Design",#date(2025,3,10),#date(2025,4,25),1},{"Data model","Engineering",#date(2025,3,3),#date(2025,4,11),1},{"Backend","Engineering",#date(2025,4,7),#date(2025,7,18),0.85},
        {"Mobile app","Engineering",#date(2025,5,5),#date(2025,8,29),0.6},{"Content","Marketing",#date(2025,5,19),#date(2025,7,31),0.7},{"Payment setup","Product",#date(2025,6,2),#date(2025,7,11),0.5},
        {"User testing","Design",#date(2025,7,14),#date(2025,8,22),0.3},{"Security check","Engineering",#date(2025,8,4),#date(2025,9,12),0.1},{"Launch campaign","Marketing",#date(2025,8,18),#date(2025,10,17),0},
        {"Training","Product",#date(2025,9,1),#date(2025,9,26),0},{"Launch","Product",#date(2025,9,29),#date(2025,10,10),0}})
in
    T
'@}
$tables['Links']=@{cols='From Page:s,To Page:s,Clicks:i';m=@'
let
    T = #table(type table [From Page = text, To Page = text, Clicks = Int64.Type], {
        {"Home","Products",420},{"Home","Offers",310},{"Home","Blog",140},{"Home","About",60},{"Products","Electronics",230},{"Products","Sports",150},{"Products","Books",90},{"Products","Garden",70},
        {"Offers","Electronics",120},{"Offers","Cart",160},{"Electronics","Cart",190},{"Sports","Cart",95},{"Books","Cart",60},{"Garden","Cart",35},{"Cart","Checkout",280},{"Cart","Help",45},
        {"Checkout","Thank you",240},{"Checkout","Help",30},{"Blog","Products",55},{"Blog","Newsletter",80},{"About","Contact",25},{"Help","Contact",40}})
in
    T
'@}
$tables['Words']=@{cols='Word:s,Mentions:i';m=@'
let
    W = {"quality","price","delivery","support","design","easy","fast","value","colour","battery","size","friendly","return","packaging","simple","durable","app","website","offer","comfort","sound","light","gift","style","refund","payment","choice","manual","screen","weight","update","warranty","store","stock","noise"},
    T = Table.FromRows(List.Transform({0..List.Count(W) - 1}, (i) => {W{i}, Number.Round(180 / (1 + i * 0.22), 0)}), type table [Word = text, Mentions = Int64.Type])
in
    T
'@}
$tables['Bridge']=@{cols='Step:s,Order:i,Amount:n,Kind:s';m=@'
let
    T = #table(type table [Step = text, Order = Int64.Type, Amount = number, Kind = text], {
        {"Profit 2024",1,420,"Total"},{"New customers",2,135,"Change"},{"Higher prices",3,60,"Change"},{"Shipping",4,-48,"Change"},{"Discounts",5,-72,"Change"},{"New products",6,95,"Change"},{"Profit 2025",7,590,"Total"}})
in
    T
'@}
$K0='0.0%'; $N0='#,0'
$measures=@(
 @('Revenue K','DIVIDE(SUM(Sales[Revenue]), 1000)',$N0),@('Cost K','DIVIDE(SUM(Sales[Cost]), 1000)',$N0),@('Profit K','[Revenue K] - [Cost K]',$N0),@('Target K','DIVIDE(SUM(Sales[Target]), 1000)',$N0),
 @('Revenue M','DIVIDE([Revenue K], 1000)','0.00'),@('Target M','DIVIDE([Target K], 1000)','0.00'),@('Total Units','SUM(Sales[Units])',$N0),@('Margin %','DIVIDE([Profit K], [Revenue K])',$K0),@('Target Met %','DIVIDE([Revenue K], [Target K])',$K0),
 @('Revenue 2024 K','CALCULATE([Revenue K], ''Calendar''[Year] = 2024)',$N0),@('Revenue 2025 K','CALCULATE([Revenue K], ''Calendar''[Year] = 2025)',$N0),
 @('Bullet Min','0','0%'),@('Bullet Mark','1','0%'),@('Bullet Max','1.3','0%'),
 @('Margin Score','ROUND(100 * [Margin %], 0)','0'),@('Target Score','ROUND(100 * [Target Met %], 0)','0'),@('Online Score','ROUND(100 * DIVIDE(CALCULATE([Revenue K], Sales[Channel] = "Online"), [Revenue K]), 0)','0'),@('Store Score','ROUND(100 * DIVIDE(CALCULATE([Revenue K], Sales[Channel] = "Store"), [Revenue K]), 0)','0'),
 @('Clicks Total','SUM(Links[Clicks])',$N0),@('Mentions Total','SUM(Words[Mentions])',$N0),@('Customer Count','COUNTROWS(Customers)',$N0),@('Average Spend','AVERAGE(Customers[Spend])',$N0),@('Average Visits','AVERAGE(Customers[Visits])','0.0'),@('Task End','MAX(Tasks[End])','yyyy-mm-dd'),@('Task Progress','AVERAGE(Tasks[Progress])','0%'),
 @('Peak Title','IF([Revenue K] = MAXX(ALL(''Calendar''[Month Start]), [Revenue K]) && [Revenue K] > 0, "Best month")',''),@('Peak Text','IF([Revenue K] = MAXX(ALL(''Calendar''[Month Start]), [Revenue K]) && [Revenue K] > 0, FORMAT([Revenue K], "#,0") & " thousand")',''))
function Write-Model($sm,$html){
  $d="$sm\definition"; [void][IO.Directory]::CreateDirectory("$d\tables")
  $ty=@{d='dateTime';i='int64';s='string';n='double'}
  foreach($n in $tables.Keys){ $x="table $(Q $n)`n`tlineageTag: $(Tag $n)`n$(if($n -eq 'Calendar'){"`tdataCategory: Time`n"})`n"
    foreach($c in $tables[$n].cols -split ','){ $p=$c -split ':'; $x+="`tcolumn $(Q $p[0])`n`t`tdataType: $($ty[$p[1]])`n$(if($n -eq 'Calendar' -and $p[0] -eq 'Date'){"`t`tisKey`n"})$(if($p[1] -eq 'd'){"`t`tformatString: yyyy-mm-dd`n"})$(if("$n.$($p[0])" -eq 'Hours.Weekday'){"`t`tsortByColumn: 'Day No'`n"})`t`tlineageTag: $(Tag "$n.$($p[0])")`n`t`tsummarizeBy: none`n`t`tsourceColumn: $($p[0])`n`n" }
    $src=($tables[$n].m.Trim().Replace("`r",'').Replace('RND',$rnd) -split "`n"|%{ "`t`t`t`t$_" }) -join "`n"
    $x+="`tpartition $(Q $n) = m`n`t`tmode: import`n`t`tsource =`n$src`n`n"; [IO.File]::WriteAllText("$d\tables\$n.tmdl",$x,$enc) }
  $x="table 'Guide Measures'`n`tlineageTag: $(Tag 'Measures')`n`n"
  foreach($m in $measures){ $x+="`tmeasure '$($m[0])' = $($m[1])`n$(if($m[2]){"`t`tformatString: $($m[2])`n"})`t`tlineageTag: $(Tag "m.$($m[0])")`n`n" }
  foreach($h in $html.Keys){ $x+="`tmeasure '$h' = $($html[$h])`n`t`tisHidden`n`t`tdisplayFolder: Lessons`n`t`tlineageTag: $(Tag "m.$h")`n`n" }
  $x+="`tcolumn Note`n`t`tdataType: string`n`t`tisHidden`n`t`tlineageTag: $(Tag 'Measures.Note')`n`t`tsummarizeBy: none`n`t`tsourceColumn: Note`n`n`tpartition 'Guide Measures' = m`n`t`tmode: import`n`t`tsource =`n`t`t`t`tlet`n`t`t`t`t    T = #table(type table [Note = text], {{`"Dummy data`"}})`n`t`t`t`tin`n`t`t`t`t    T`n`n"
  [IO.File]::WriteAllText("$d\tables\Guide Measures.tmdl",$x,$enc)
  [IO.File]::WriteAllText("$d\database.tmdl","database`n`tcompatibilityLevel: 1606`n",$enc)
  [IO.File]::WriteAllText("$d\relationships.tmdl","relationship $(Tag 'r1')`n`tfromColumn: Sales.Date`n`ttoColumn: Calendar.Date`n`nrelationship $(Tag 'r2')`n`tfromColumn: Daily.Day`n`ttoColumn: Calendar.Date`n",$enc)
  $refs=(@($tables.Keys)+'Guide Measures'|%{ "ref table $(Q $_)" }) -join "`n"
  [IO.File]::WriteAllText("$d\model.tmdl","model Model`n`tculture: en-US`n`tdefaultPowerBIDataSourceVersion: powerBI_V3`n`tsourceQueryCulture: en-US`n`tdataAccessOptions`n`t`tlegacyRedirects`n`t`treturnErrorValuesAsNull`n`nannotation __PBI_TimeIntelligenceEnabled = 0`n`n$refs`n`n",$enc)
  [IO.File]::WriteAllText("$sm\definition.pbism","{`n  `"version`": `"4.2`",`n  `"settings`": {}`n}",$enc) }
