# Power BI Visuals Guide | دليل أشكال Power BI

By **Hussam Elkhawad** · [LinkedIn](https://www.linkedin.com/in/hussam-elkhawad/)

40 free Power BI visuals, one working page each, in **English** and **Arabic**. Every page explains what the visual is, when to use it, its fields, the steps, what to watch out for, and ideas for your projects.

**[Download everything (ZIP)](https://github.com/HussamElkhawad/power-bi-visuals-guide/archive/refs/heads/main.zip)** · [English PDF](Power%20BI%20Visuals%20Guide%20-%20English.pdf) · [Arabic PDF](Power%20BI%20Visuals%20Guide%20-%20Arabic.pdf) · [بالعربية](#بالعربية)

![English index](images/index-en.png)

## How to open it

1. Download the ZIP and extract the whole folder to a short path, such as `C:\Guide`.
2. In a recent Power BI Desktop, open `Power BI Visuals Guide - English.pbip` (or `Power BI Visuals Guide.pbip` for Arabic). The first open needs internet access to download the visuals.
3. Select **Refresh now** to load the sample data.
4. In Power BI Desktop, hold Ctrl when you click a navigation button.

**All data is invented.** Formulas inside the file generate it for a shop that does not exist.

## The 40 visuals

| Group | Visuals |
|---|---|
| Compare | Tornado, Bullet, Radar, Dot Plot, Lollipop\*, Dumbbell\*, Radial Bar\*, Parallel Coordinates\* |
| Parts and flow | Sunburst, Aster, Mekko, Sankey, Chord, Force-Directed Graph, Waffle\*, Waterfall\* |
| Spread and relations | Histogram, Enhanced Scatter, Table Heatmap, Word Cloud, Box Plot\*, Violin\*, Beeswarm\*, Punch Card\* |
| Over time | Stream Graph, Pulse, Line Dot, Gantt, Ridgeline\*, Calendar Heatmap\*, Slope\*, Bump\* |
| KPIs and filters | Tachometer, Multi KPI, Dual KPI, Power KPI, Timeline Slicer, Chiclet Slicer, Text Filter, HTML Content |

\* Drawn with [Deneb](https://deneb-viz.github.io/). The Vega-Lite specification is in `deneb/`, ready to paste.

![Examples](images/examples.png)

## Change it

The texts are in `build/lessons.en.txt` and `build/lessons.txt`. Close Power BI, edit them, then run `build/build.ps1 -Lang en` or `build/build.ps1`. `build/pdf.ps1` rebuilds the PDF files.

## Credits and license

The visuals are not included here: Power BI downloads them from Microsoft's store, and each keeps its own license. 25 are published by Microsoft. HTML Content is by Daniel Marsh-Patrick, and Deneb is by Daniel Marsh-Patrick and contributors.

The guide itself (pages, lessons, images and PDF files) is under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). You may use, share and change it, but you must keep this credit:

> Power BI Visuals Guide by [Hussam Elkhawad](https://www.linkedin.com/in/hussam-elkhawad/)

The scripts in `build/` and the specifications in `deneb/` are under the MIT License. See [LICENSE](LICENSE).

---

<div dir="rtl">

## بالعربية

إعداد **Hussam Elkhawad** · [LinkedIn](https://www.linkedin.com/in/hussam-elkhawad/)

40 شكلًا مجانيًا في Power BI، لكل شكل صفحة تعمل مع شرح: ما هو، ومتى تستخدمه، وحقوله، وخطوات إضافته، وما تنتبه له، وأفكار لمشاريعك.

**كل البيانات وهمية.** تولدها معادلات داخل الملف لمتجر غير موجود.

1. [نزّل الملف المضغوط](https://github.com/HussamElkhawad/power-bi-visuals-guide/archive/refs/heads/main.zip) وفك ضغطه كاملًا في مسار قصير، مثل `C:\Guide`.
2. افتح `Power BI Visuals Guide.pbip` في إصدار حديث من Power BI Desktop. تحتاج إلى إنترنت أول مرة لتنزيل الأشكال.
3. اضغط **Refresh now** لتحميل البيانات.
4. داخل Power BI Desktop، اضغط Ctrl مع النقر على أزرار التنقل.

للقراءة فقط: [ملف PDF بالعربية](Power%20BI%20Visuals%20Guide%20-%20Arabic.pdf)

الترخيص: يمكنك استخدام الدليل ومشاركته وتعديله، بشرط إبقاء اسم Hussam Elkhawad ورابط صفحته (CC BY 4.0).

</div>

![الفهرس بالعربية](images/index-ar.png)
