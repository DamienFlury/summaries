// ============================================================================
//  Data Analytics (OST, DataAna FS26) — Exam Cheat-Sheet
//  Prof. Stefan Keller · open-book exam Tue 2026-06-30
//
//  LAYOUT BUDGET
//  -------------
//  4 A4 pages, landscape, 4 columns @ 6.8pt  =  16 column-units total.
//
//  REALITY CHECK (after building W1): even this "light" intro week filled
//  ~2 columns. Measured/projected at this density:
//
//    W1   BI / DataViz ......................... ~2.0 col   <-- DONE (measured)
//    W2   OLAP/DW/dim-modeling/analytical SQL .. ~2.5 col   <-- DONE (measured)
//    W3-4 Spatial + PostGIS ................... ~3.0 col   <-- DONE (measured)
//    W5-6 Big Data / Cloud .................... ~3.0 col   <-- DONE (measured)
//    W7-8 ETL / ELT ........................... ~2.0 col   (placeholder banners)
//    W9   Data Mining / preprocessing (1) ..... ~1.0 col   (placeholder banner)
//    W10  Preprocessing (2&3) ................. ~2.0 col   <-- DONE (measured)
//    W11  Association + Classification (1) .... ~3.0 col   <-- DONE (measured)
//    W12  Classification (2&3): trees/kNN/ens .. ~3.0 col   <-- DONE (measured)
//    W13  Clustering (1&2): dist/kmeans/hier ... ~3.0 col   <-- DONE (measured)
//    W14  Clustering (3&4): GMM/EM/DENCLUE/eval  ~3.0 col   <-- DONE (measured)
//    ----------------------------------------------------
//    PROJECTED TOTAL .......................... ~22 col    > 16 available
//    -- W1-6 + W10-14 written; W7-9 are placeholders --
//
//  => Won't fit 4 pages at this density. Levers when we get there:
//     (a) drop body text to 6pt  (~+12% capacity),
//     (b) go to 5 columns,
//     (c) be more telegraphic in later weeks (trim prose, lean on tables).
//  Plan: keep 6.8pt for now; tighten/condense as weeks are added.
//
//  Exam is in German -> German terms kept in (parentheses).
//  Add later weeks by appending more `== Week NN ...` sections.
// ============================================================================

#set page(
  paper: "a4",
  flipped: true,            // landscape
  margin: (x: 0.35cm, y: 0.35cm),
)
// 4 columns via the `columns` function so we can tighten the gutter
// (page-level `columns:` would force the default ~4%-of-width gap).
#show: columns.with(4, gutter: 0.7em)
#set text(font: "Noto Sans", size: 6.8pt, lang: "de", hyphenate: true)
#set par(justify: true, leading: 0.42em, spacing: 0.55em)
#show raw: set text(font: "Fira Code", size: 6.3pt)

// ---- accent colours -------------------------------------------------------
#let accent = rgb("#7b1fa2")    // OST purple
#let soft   = rgb("#f1e6f5")

// ---- list tightening ------------------------------------------------------
#set list(indent: 0.5em, body-indent: 0.32em, spacing: 0.34em, marker: text(accent)[•])
#set enum(indent: 0.5em, body-indent: 0.32em, spacing: 0.34em)

// ---- heading styles -------------------------------------------------------
// Level-1 = week banner (spans the column, coloured bar)
#show heading.where(level: 1): it => block(
  width: 100%, fill: accent, inset: (x: 4pt, y: 2.5pt), radius: 1.5pt,
  below: 0.5em, above: 0.7em,
  text(fill: white, weight: 800, size: 8pt, it.body),
)
// Level-2 = topic header inside a week
#show heading.where(level: 2): it => block(
  below: 0.35em, above: 0.55em,
  text(fill: accent, weight: 700, size: 7.4pt, it.body),
)

// ---- inline helpers -------------------------------------------------------
// lead term in bold purple, then explanation
#let t(term, body) = [#text(fill: accent, weight: 700)[#term] — #body]
// key German exam term
#let de(x) = text(style: "italic")[(#x)]
// boxed mnemonic / "merke"
#let merke(body) = block(
  width: 100%, fill: soft, inset: 3pt, radius: 1.5pt, below: 0.45em,
  text(size: 6.6pt)[#body],
)

// ===========================================================================
// TITLE
// ===========================================================================
#place(top + center, scope: "parent", float: true, clearance: 6pt)[
  #text(fill: accent, weight: 900, size: 12pt)[Data Analytics — Cheat-Sheet]
  #h(0.6em)
  #text(size: 7pt, fill: gray)[OST · DataAna FS26 · Prof. S. Keller · open-book]
]

// ###########################################################################
// WEEK 01 — Business Intelligence & Data Visualization
// ###########################################################################
= W1 · Business Intelligence & Data Visualization

== Datenkompetenz (Data Literacy)
Fähigkeit, Daten *kritisch* zu sammeln, managen, bewerten und anwenden.
Daten sind kein Selbstzweck. 4 Leitfragen für daten­gestützte Entscheidungen:
- *Was will* ich? — konkrete Anwendung in der realen Welt
- *Was kann* ich? — Datenquellen + Qualität + Stand der Technik (Möglichkeiten & Grenzen)
- *Was darf* ich? — Recht: Datenschutz, Urheberrecht, Lizenzen
- *Was soll* ich? — normativ: Daten zum Wohl von Individuum & Gesellschaft
#text(size: 6pt, fill: gray)[Quelle: Stifterverband, Charta Data Literacy]

== Skalenniveaus — Merksatz *NOIR*
#text(size: 6pt)[(Stevens 1946, "Scales of Measurement")]. Daten = Sammlung von Messungen/Beobachtungen; Skalenniveau beschreibt Eigenschaften eines Attributs/Merkmals.

#table(
  columns: (auto, 1fr, auto),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  align: (left, left, left),
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Skala], text(weight: 700)[Operationen], text(weight: 700)[Beispiel],
  [#strong[N]ominal], [`= ≠` (Gleichheit)], [Automarke, \{0,1\}],
  [#strong[O]rdinal], [`= ≠ < >` (Rang)], [Rangplätze, Noten],
  [#strong[I]ntervall], [`= ≠ < > + −`], [Temperatur °C, Datum],
  [#strong[R]atio #linebreak() (Verhältnis)], [`= ≠ < > + − × ÷`], [Preis, %, Gewicht],
)
- *Nominal*: Name; binär/dichotom = Spezialfall. *Ordinal*: Rang, Intervalle *nicht* äquidistant.
- *Intervall*: äquidistant, *kein* natürl. Nullpunkt → Differenzen ok, Verhältnisse nicht. *Ratio*: *absoluter* Nullpunkt → Verhältnisse sinnvoll (Absolutskala = natürl. Einheit, z.B. Stückzahl).

#merke[*Qualitativ* (kategorisch) = Eigenschaften → Nominal/Ordinal · meist Text.
*Quantitativ* = Mengen, numerisch → *diskret* (ganze Zahlen, Anzahl) vs *kontinuierlich* (Intervall/Ratio).]

== Business Intelligence (BI) vs DSS
- #t([BI-Tools], [Tools/Technologien um Daten zu *sammeln, analysieren* und in Erkenntnisse/Wissen für fundierte Geschäftsentscheidungen zu wandeln. Umfasst Analyse, Data Mining, Data Warehousing, Reporting.])
- #t([DSS], [#de[Entscheidungs­unterstützungs­system] — computergestütztes Infosystem mit *Methoden*, das Entscheidern hilft (Ist-Zustand, *zurückblickende* Analyse).])
- #t([BI vs DSS], [BI liefert *Daten & Erkenntnisse* für die Entscheidung; DSS liefert die *Werkzeuge & Methoden* dafür.])
- Synonyme: "Dashboards", Datenvisualisierungs-/Publikations-Werkzeuge; früher = *Decision Support Systems*.

== DSS-Methoden (3 Ansätze)
- *Datenbankansatz* (inkl. Viz): Nutzer befragen → konzeptionelles Modell → logisches Modell/Visualisierung → erneut befragen (iterativ).
- *Data-Mining-Ansatz*: Lerndatensatz → Modell bauen → Testdatensatz → berechnen wie gut das Modell passt.
- *Informationsbeschaffung*: Nutzer nach Relevanz fragen → Retrieval-Algorithmus modelliert Relevanz → Vergleich via *Recall* & *Präzision*.

== BI/DSS-Tools & Funktionen
- Verbreitetste (kommerziell): *Tableau*, *Microsoft Power BI*.
- Weitere: Looker (ex Google Data Studio), *Apache Superset* (Open Source, self-hosted), Oracle Analytics, Datawrapper (Journalismus), GenAI-Chatbots.
- Gemeinsame Funktionen: *Analysieren* (selektieren/filtern/aufbereiten) → *Visualisieren* (Listen, Diagramme, Karten) → *Präsentieren* (Cockpit/Dashboard) → *Publizieren* (übers Web teilen) · + Benutzerverwaltung.

#merke[*Excel-Quiz*: Was kann Excel/Calc *nicht*? → *Big Data*. (Pivotieren, Joinen, Visualisieren, geografische Datentypen kann es.)]

== Evolution der BI
- *1990er*: BI Reporting, OLAP & Data Warehouse (Business Objects, SAS, Cognos).
- *2000er — Speed*: Interactive BI & In-Memory-RDBMS (QlikView, Tableau, HANA). *— Scale*: Big Data Batch & verteilter Store (Hadoop/Spark, HBase/Cassandra).
- *2010er*: Big Data Real-Time & Single View → *Graph-Datenbanken*.

== DataViz vs InfoViz
- #t([DataViz], [Daten *grafisch* darstellen → Menschen erkennen Muster schneller; Diagramme/Karten für Analyse oder Kommunikation.])
- #t([InfoViz], [baut auf DataViz auf, geht weiter → *interaktive* Viz-Systeme: Wahrnehmung/Kognition, Aufgaben, statische & dynamische UIs, Interaktion, Evaluation, Daten­vorbereitung/Uncertainty.])
#merke[*DataViz* = gute grafische Kodierung. *InfoViz* = grafische Kodierung *+ Interaktion, UI/UX, Kognition als System*.]

== Datenperspektiven (Peuquet 1994)
- *What?* (thematic) — was in den Daten steckt: Kategorien/Werte via Vergleiche & Verteilungen.
- *When?* (temporal) — Veränderung über Zeit: Zeitreihen, Trends, Vorher/Nachher.
- *Where?* (spatial) — wo etwas auftritt: Werte auf Karten, Hotspots/Gradienten.
- *With whom?* (network) — Beziehungen/Flüsse zwischen Akteuren als Netzwerke.

== Visuelle Datenanalyse
Menschen vergleichen Zahlen schlecht, erkennen grafische *Muster* gut → Viz = *eigene Analysetechnik*, nicht nur Veranschaulichung.

== Klassiker: Tufte & Bertin
- *Tufte* (1942–): bekanntester Grafikdesigner, US-Statistiker/Infowissenschaftler.
- *Bertin* (1918–2010): frz. Kartograf; Theorie der *6 graphischen Variablen* — Kartenzeichen aus *Farbe, Form, Muster, Helligkeit, Richtung, Grösse*. Empfehlung je nach Skalenniveau. Buch "Sémiologie Graphique" (1967).

== Skalenniveau → Diagramm / Karte
#table(
  columns: (auto, 1fr, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Skala], text(weight: 700)[Business Chart], text(weight: 700)[Karte (Punkt/Linie/Fläche)],
  [Nominal], [Torten-, Balkendiagramm], [Dot · Network · Colored-area map],
  [Ordinal], [gestapelte Balken, Punktdiagr.], [Symbol · Ordered-network · Ordered-colored],
  [Intervall], [Linien-, Streudiagramm], [Graduated-symbol · Flow · Choropleth],
  [Ratio], [Histogramm, Boxplot], [(wie Intervall)],
)

== Richtige Grafik wählen — 7 Nachrichtentypen
#text(size: 6pt, fill: gray)[(Stephen Few 2004, "Selecting the Right Graph")]
#table(
  columns: (1fr, auto),
  inset: (x: 2.5pt, y: 1.6pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Botschaft], text(weight: 700)[Diagramm],
  [Nominaler Vergleich], [Bar (h/v)],
  [Zeitserie], [Linie (h)],
  [Rangfolge], [Balken (h)],
  [Teil-zu-Ganzes], [Bar (h/v)],
  [Abweichung], [Bar (h/v)],
  [Häufigkeitsverteilung], [Bar (h)],
  [Korrelation], [Scatter Plot],
)
- Entscheidungs-Hilfen: *Pie Chart Decision Tree*, *data-to-viz.com*.
- Gute Karte: wenige, lesbare Symbole; schlecht: überladene, überlappende Pins.

// ###########################################################################
// WEEK 02 — OLAP, Data Warehouse & analytisches SQL
// ###########################################################################
= W2 · OLAP, Data Warehouse & analytisches SQL

== OLTP vs OLAP — 5 Achsen
#de[operatives System] vs #de[auswertungsorientiertes System]. Ein Speicher kann *nicht* für beides optimiert werden → separates DW.
#table(
  columns: (auto, 1fr, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Achse], text(weight: 700)[OLTP], text(weight: 700)[OLAP],
  [Queries], [viele, kurz, gleichzeitig], [wenige, komplex],
  [Daten/Query], [klein, aktuell], [gross, + historisch],
  [Tuning], [schnelle Writes], [schnelle Reads (read-only)],
  [Schema], [normalisiert (3NF)], [denormalisiert (Stern)],
)
*Pipeline*: Quellen → *ETL* → DW → (Refresh) → Data Mart / Cube → Reporting.

== Sternschema & dimensionale Modellierung
- #t([Grain], [#de[Granularität] — feinste Detailstufe einer Faktzeile. *Einbahnstrasse*: hochaggregieren geht, Detail nie zurückholen → immer feinst sinnvoll modellieren.])
- #t([Faktentabelle], [nur numerische, *aggregierbare* Masse + FKs; riesig, wächst (Events).])
- #t([Dimensionstabelle], [beschreibender Kontext, lesbar; klein, stabil, denormalisiert; *Surrogat-Key* (PK) + *Business-Key*.])
- #t([Konformierte Dim.], [gleiche Bedeutung über mehrere Faktentabellen → Vergleichbarkeit (Ist vs Budget).])
#table(
  columns: (auto, 1fr, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[], text(weight: 700)[Stern], text(weight: 700)[Schneeflocke],
  [Dim.], [flach, denormalisiert], [normalisiert (1 Tab./Stufe)],
  [Joins], [1 Hop, wenige], [Kette, mehr],
  [Trade], [Redundanz egal, schnell], [weniger Duplikate],
)
#merke[DW bevorzugt *Stern* — harmlose Redundanz gegen weniger Joins (OLAP = Lese-Priorität). Mischformen erlaubt.]

== Fakten-Typen & Spezial-Dimensionen
#table(
  columns: (auto, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Typ], text(weight: 700)[Der eine Test],
  [Transaktion], [*kein Event → keine Zeile*; nach Insert immutabel],
  [Period. Snapshot], [Zustand je Periode; neue Zeile je Intervall, nie geändert],
  [Akkum. Snapshot], [*eine* lebende Zeile pro Prozess; bei Meilensteinen aktualisiert],
)
- #t([Entartete Dim.], [#de[degenerate] — ID in Fakt ohne eigene Tabelle (Bestell-/Auftragsnr.).])
- #t([Rollenspielende Dim.], [eine Dim. mehrfach in versch. Rollen gejoint (Zeit = Bestell- & Lieferdatum).])
- #t([Müll-Dim.], [#de[junk] — korrelierte Low-Cardinality-Flags in *eine* Dim. gebündelt.])

== Slowly Changing Dimensions (SCD)
#table(
  columns: (auto, 1fr, auto),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Typ], text(weight: 700)[Mechanismus], text(weight: 700)[Historie],
  [1], [überschreiben (in place)], [keine — verfälscht Vergangenheit],
  [2], [neue Zeile + `valid_from`/`valid_to`], [voll (die übliche)],
  [3], [Zusatzspalte (`prev_*`)], [partiell],
)
#merke[*SCD2 erzwingt Surrogat-PK*: 1 Entität = mehrere Zeilen. `GROUP BY business_key` → Versionen *zusammenfassen* (Total) · `GROUP BY surrogat_PK` → Versionen *behalten* (Werte gültig zum Zeitpunkt). PostgreSQL hat *keine* System-Versionierung → SCD2 manuell.]
```sql
-- neue Version: PK versetzen, alte Zeile schliessen
INSERT INTO dim_customer
  SELECT cust_id + 100000, name, ..., 'new_city',
         DATE '2013-02-01', 'infinity'::DATE
  FROM dim_customer WHERE cust_id = 1001;
UPDATE dim_customer SET scd_valid_to = DATE '2013-02-01'
  WHERE cust_id = 1001;
```

== Analytisches SQL: ROLLUP / CUBE / GROUPING SETS
#table(
  columns: (auto, 1fr, auto),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Operator], text(weight: 700)[liefert], text(weight: 700)[\# Sets (n Spalten)],
  [ROLLUP], [hierarch. Zwischensummen rechts→links + Total], [$n + 1$],
  [CUBE], [*alle* Kombinationen (Potenzmenge)], [$2^n$ (explodiert!)],
  [GROUPING SETS], [genau die gelisteten Sets], [frei wählbar],
)
```sql
GROUP BY ROLLUP (modell, jahr);
GROUP BY CUBE (modell, jahr);
GROUP BY GROUPING SETS ((modell,jahr), modell, ());  -- = ROLLUP oben
```
#merke[*NULL-Falle*: `NULL` in gruppierter Spalte = "über alle Werte aggregiert" (Subtotal), kein echter NULL. `GROUPING(col)` = 1 wenn aggregiert, 0 wenn echter Wert → im `CASE` abfangen:]
```sql
SELECT CASE WHEN GROUPING(genre)=1 THEN 'Alle' ELSE genre END, sum(anzahl)
FROM ... GROUP BY CUBE(genre, gender);
```

== Pivot (Zeilen → Spalten)
```sql
-- modern (SQL:2023), portabel
SUM(anzahl) FILTER (WHERE jahr=1990) AS "1990"
-- überall lauffähig (Fallback)
SUM(CASE WHEN jahr=1990 THEN anzahl END) AS "1990"
```
PostgreSQL: `crosstab()` (dynamisch) · `UNPIVOT` = Umkehrung (Spalten → Zeilen).

== Window Functions (`OVER` / `PARTITION BY`)
#merke[*GROUP BY* kollabiert je Gruppe auf 1 Zeile. *PARTITION BY* behält *jede* Zeile und hängt den berechneten Wert an (andere Kardinalität!).]
#table(
  columns: (auto, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Funktion], text(weight: 700)[bei Gleichstand (Bsp. 1,1,?)],
  [`ROW_NUMBER()`], [immer eindeutig → 1,2,3],
  [`RANK()`], [teilt Rang, *Lücke* danach → 1,1,3],
  [`DENSE_RANK()`], [teilt Rang, *keine* Lücke → 1,1,2],
  [`NTILE(n)`], [n gleich grosse Buckets (Quartile)],
)
```sql
SUM(salaer) OVER (PARTITION BY abtnr)                       -- Abt.-Total je Zeile
RANK()      OVER (PARTITION BY abtnr ORDER BY salaer DESC)  -- Rang in Abt.
AVG(x) OVER (ORDER BY monat ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) -- 3-Mt-Schnitt
LAG(x, 3)   OVER (ORDER BY monat)                           -- Wert 3 Zeilen zurück
```
#merke[*Default-Frame-Falle*: `ORDER BY` im `OVER` *ohne* Frame = `RANGE UNBOUNDED PRECEDING → CURRENT ROW` = *laufende Summe* (YTD), nicht ganze Partition! Für ganze Partition: `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING`.]
```sql
-- Top-N: ranken in CTE, dann filtern
WITH r AS (SELECT name, sum(totpreis) s,
                  RANK() OVER (ORDER BY sum(totpreis) DESC) rang
           FROM faktbestellung JOIN dimkunde USING(kunden_id) GROUP BY name)
SELECT * FROM r WHERE rang <= 3;
```

== OLAP-Würfel & Operationen
#de[OLAP-Würfel] = multidim. Array: *Masse* (numer. Zellen) + *Dimensionen* (Achsen) mit *Members* & Hierarchien (Alle → Rotweine → Merlot). Abfrage via *MDX* (nicht SQL).
#table(
  columns: (auto, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Operation], text(weight: 700)[Wirkung],
  [Slice], [1 Dimension auf einen Member fixieren (1 Schnitt)],
  [Dice], [Teilbereich auf mehreren Dim. (viele Schnitte)],
  [Drill-down ↓], [mehr Detail, Hierarchie runter],
  [Roll-up ↑], [weniger Detail, Hierarchie hoch],
)
#merke[*Pivot* = Achsen tauschen. *Materialisierungs-Gitter*: gespeichertes Aggregat T beantwortet Query A *gdw.* gerichteter Pfad T → … → A existiert (Grain = Einbahn).]

== Datenplattformen
#table(
  columns: (auto, 1fr, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Plattform], text(weight: 700)[Struktur], text(weight: 700)[Governance / Minus],
  [Warehouse], [zentral, schema-on-*write*], [zentral · schwere ETL, starr],
  [Lake], [roh, schema-on-*read*], [wenig Regeln · "Swamp"-Risiko],
  [Mesh], [domänen-eigenes Datenprodukt], [Domäne + zentr. Standards · Koordination],
  [Space], [föderiert, *keine* zentr. Kopie], [shared, Datensouveränität · Recht/Trust],
)

// ###########################################################################
// WEEK 03 — Spatial Data Analytics (intro)
// ###########################################################################
= W3 · Spatial Data Analytics — GIS & Geodaten

== Was es ist & GIS-Modell *EVAP*
Spatial / spatio-temporal = kombinierte Analyse von *Wo?* + *Wann?* (Muster, Verteilungen). Fokus W3–4: *Vektor*-Geodaten, meist als Web-Karten (Raster nur kurz). ~20–60 % aller Daten haben Raumbezug.
GIS (Geo-Informationssystem, Bartelme 1989) = 4 Funktionen *EVAP*:
- #t([E — Erfassung], [outdoor GPS/GNSS (freier Himmel), DGPS genauer; indoor WLAN/Bluetooth/LiDAR/ARKit.])
- #t([V — Verwaltung], [beliebige DB (PostGIS, Oracle, MS SQL, DuckDB) — braucht Geo-Typen, -Funktionen, *2-D-Index*.])
- #t([A — Analyse], [die "hohe Kunst": räumliche Queries & Modelle.])
- #t([P — Präsentation], [Karte, Grafik, Tabelle, Zahl; im Web.])
#merke[Privacy: nur *4 Raum-Zeit-Punkte* (Zeit+Ort) re-identifizieren *95 %* der Personen (de Montjoye).]

== Koordinatensysteme (CRS) & EPSG
Erde = Geoid ≈ Ellipsoid; Karte/Screen flach → *Projektion* auf Ebene (Nordwert = Y, Ostwert = X). CRS bündelt das + bekommt Code. Synonyme: KRS · KBS · CRS · SRS · SRID.
#table(
  columns: (auto, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[EPSG], text(weight: 700)[was],
  [*4326*], [WGS84 — geographisch, *Grad*, lat/lon ("GPS"), z.B. 47.223, 8.817],
  [*3857*], [Web-Mercator — kartesisch/metrisch; *Google/OSM-Webkarten*],
  [*2056*], [CH LV95 — Schweiz, metrisch, 7-stellig (2 704 404 / 1 231 247)],
  [21781], [CH LV03 — *altes* Schweizer System],
)
#merke[lat/lon auf *5 Nachkommastellen* ≈ wenige Meter (mehr = Scheingenauigkeit). pgAdmin-Viewer braucht 4326 → sonst `ST_Transform(geom, 4326)`.]

== Layer, Spatial Join, Vektor vs Raster
#merke[*Raumbezug = universeller Fremdschlüssel*: gemeinsame Koordinaten verbinden unabhängige Themen → *Spatial Join*. Die Kern-Power von GIS.]
*Layer-/Ebenenprinzip*: unabhängige Layer (Bevölkerung, Klima, Nutzung…) per Koordinaten stapeln → neue Info ableiten. Geocoding (Adresse → Koord.) = Data Enrichment.
Zwei Sichten: diskrete *Objekte* (Gebäude) vs kontinuierliche *Felder* (Luftdruck). Zwei Kodierungen:
#table(
  columns: (auto, 1fr, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[], text(weight: 700)[Vektor], text(weight: 700)[Raster],
  [Was], [Geometrie Punkt/Linie/Fläche + Topologie], [Gitter/Zellen, 1 Wert/Zelle (Pixel)],
  [Stärke], [einzeln adressierbar, *rechenbar*], [*schneller* anzuzeigen, *billiger*],
  [Format], [GeoJSON, GeoPackage], [GeoTIFF],
)
*Feature Class* = Geodaten-Tabelle: *genau 1 Geometrie-Attribut* + viele Sachattribute. Daten sind *grafiklos* → Bild in Echtzeit gerendert (skalen- & mengenabhängige Darstellung, z.B. Punkt-Clustering).

== GIS-Dateiformate
#table(
  columns: (auto, auto, 1fr),
  inset: (x: 2.5pt, y: 1.6pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Format], text(weight: 700)[Art], text(weight: 700)[Notiz],
  [GeoJSON], [Vektor], [web, *lesbar*; FeatureCollection → features],
  [GeoPackage `.gpkg`], [Vektor], [SQLite-binär, "besseres Shapefile", Standard],
  [Shapefile], [Vektor], [binär, ≥2 Dateien (.shp+.dbf); *veraltet*],
  [DXF], [Vektor/CAD], [nur Geometrie, *keine* Attribute],
  [GeoParquet], [Vektor], [spaltenorientiert, komprimiert, schnell],
  [GeoTIFF], [Raster], [*der* Standard (PNG/JPG brauchen Worldfile)],
)
CSV nur für Punkte (lat/lon); Linien via OGC-*WKT* `LINESTRING(10 10, 20 20)`.

// ###########################################################################
// WEEK 04 — Spatial SQL & PostGIS
// ###########################################################################
= W4 · Spatial SQL & PostGIS

== Geometrie-Typen & WKT
`GEOMETRY` = abstrakter Supertyp. Konkret: *POINT, LINESTRING, POLYGON* + ihre `MULTI*`-Varianten + `GEOMETRYCOLLECTION`. User-Defined Type (SQL:99) nach OGC / SQL-MM.
```sql
geom GEOMETRY(POINT, 4326)                          -- Typ + CRS-Code
ST_GeometryFromText('POINT(8.818 47.226)', 4326)    -- WKT (Well-Known Text)
```
#merke[*#1 Trap — lon/lat-Reihenfolge*: man sagt lat/lon, WKT/PostGIS wollen *lon zuerst, dann lat* = *X (Ost) vor Y (Nord)*. Rapperswil = `POINT(8.818 47.226)`. Merksatz "Länge lang, Breite breit" — Longitude kommt zuerst.]

== PostGIS & GiST-Index
`CREATE EXTENSION postgis;` — reifste OSS-Spatial-DB; OGC *Simple Features for SQL*, 330+ Funktionen.
#merke[*Spatial Index = GiST* = *R-Baum* (multidimensional, balanciert) → macht räumliche Filter schnell (≠ B-Baum, der ist 1-D).]
```sql
CREATE INDEX i_geom ON t USING gist(geom);
```
Konstruktoren: `ST_GeomFromText`, `ST_MakePoint(x,y)`+`ST_SetSRID`, `ST_Point(x,y,srid)`. Inspect: `ST_AsText` / `ST_AsGeoJSON`.

== ST\_-Funktionsfamilien (nach Rückgabetyp)
#table(
  columns: (auto, auto, 1fr),
  inset: (x: 2.5pt, y: 1.6pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Familie], text(weight: 700)[liefert], text(weight: 700)[Beispiele],
  [Konstruktor], [geom/text], [`ST_GeomFromText` · `ST_AsText` · `ST_Transform`],
  [Messung], [*Zahl*], [`ST_Length` · `ST_Area` · `ST_Distance`],
  [Beziehung], [*bool*], [`ST_Intersects` · `ST_DWithin` · `ST_Within`],
  [Processing], [geom], [`ST_Buffer` · `ST_Intersection` · `ST_ConvexHull`],
  [Aggregat], [skalar geom], [`ST_Union` (löst Grenzen)],
)
#merke[*ST\_Distance-Falle*: Distanz in *CRS-Einheiten* → in 4326 = *Grad* (unbrauchbar als Länge). Lösung: erst `ST_Transform(g, 2056)` (metrisch), oder `ST_DistanceSphere` für lat/lon.]
⚠ Processing kann unerwartete Geom-Typen liefern (Punkt/Linie/Collection).

== Räumliche Beziehungen & Index-Trick
3 Arten: *Nähe* (Distanz) · *Nachbarschaft* (berühren/Konnektivität) · *Containment* (innen/Überlappung).
#merke[Bevorzuge *ST\_Intersects* (und *ST\_DWithin(g1,g2,d)*): nutzen GiST-Index *automatisch* via Bounding-Box-Operator `&&` (erst billige BBOX, dann exakt). Schreibe *nicht* `ST_Distance(...) < d`.]
Spatial Join = Join auf räumliches Prädikat statt Schlüssel-Gleichheit:
```sql
SELECT b.name, k.name FROM berge b JOIN kantone k ON ST_Within(b.geom, k.geom);
```

== OpenStreetMap als Quelle
Attribute = *Tags* (key/value). Konzept: Point/Line/Area. Physisch: *Nodes, Ways, Relations* — nur *Nodes* tragen Koordinaten, Way = Array von Nodes. Zugriff: *Overpass API/Turbo* (Overpass QL) · *PostPASS* = SQL-Frontend zu weltweitem OSM-PostGIS (stündlich). JSON-Tag lesen: `tags->>'amenity'`; BBOX-Index-Filter `geom && {{bbox}}`. OGC-Web-APIs: *WFS* → OGC API Features (Vektor), *WMS* → OGC API Maps (Raster).

// ###########################################################################
// WEEK 05 — Big Data Analytics & Cloud (1)
// ###########################################################################
= W5 · Big Data Analytics & Cloud (1)

== Big Data: die V's & Small/Medium/Big
*4 (+1) V's*: *Volume* (Menge) · *Variety* (Formen: struktur. + semi/unstruktur.) · *Velocity* (Tempo, oft Streaming) · *Veracity* (Vertrauen/Unsicherheit) · + *Value* (Geschäftsnutzen, 5., 2015).
#merke[Keller definiert nach *wo die Daten passen*, nicht nach Bytes: *Small* = in RAM (Pandas/R) · *Medium* = auf Disk, nicht RAM (DuckDB, Spark lokal) · *Big* = weder Disk noch RAM einer Maschine → *verteilte Systeme*.]
"Big Data is Dead" (Tigani 2023): meiste Datasets unter 100 GB → oft reicht *1 dicke Maschine + DuckDB* statt Cluster.

== Scale Up vs Scale Out
#table(
  columns: (auto, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[], text(weight: 700)[Idee · Mittel · Limit],
  [*Scale UP* (vertikal)], [1 grössere Maschine · *In-Memory Column Stores* · RAM/CPU-Decke],
  [*Scale OUT* (horizontal)], [viele Commodity-Knoten · *Shared Nothing* + Parallelität → verteilt · Koordination/Netz],
)
*Shared Nothing* = jeder Knoten eigene CPU/RAM/Disk, teilt nichts, nur Netz → günstig & fehlertolerant; Basis von MapReduce, Spark, Cloud-DW.

== In-Memory & Column Store; Volcano vs Vectorized
*Column Store* (spaltenorientiert): Spalten zusammenhängend → *bessere Kompression & Indizes* (1 Typ/Spalte). *In-Memory*: RAM als primärer Speicher; Persistenz via *WAL* / Snapshots.
#merke[*Row vs Column*: Spalten → OLAP-*Reads 10–100× schneller* (nur nötige Spalten, gut komprimiert); aber *langsam bei Insert/Update* (1 Zeile betrifft alle Spalten) → schlecht für OLTP. Spiegelt OLTP-Row / OLAP-Column aus W2.]
Produkte: *SAP HANA* (column + in-memory) · *DuckDB* (column, in-process, OSS, über RAM) · MS SQL columnstore · Oracle. Optimierungen: Caching/Mat. Views, *Bitmap-Indizes* (klassisch DW), parallele Query (CPU/GPU).
#merke[*Volcano* = tuple-at-a-time (1 Zeile ganz, viel Overhead) vs *Vectorized* = Batches/Vektoren → *SIMD*, wenig Overhead (natürlich für Column Stores). ≠ "Vector Stores" (Embedding-DBs)!]

== MapReduce (Google 2004)
Funktionales Modell für verteilte Verarbeitung: *Map* (k/v → Zwischen-k/v) · *Shuffle & Sort* (gruppiert keys) · *Reduce* (fasst alle Werte gleichen keys zusammen) · *Partition* default `hash(key) mod N`. Kanonisch: Word-Count.
#merke[Cons: *Master = Single Point of Failure* & Bottleneck; disk-lastig zwischen Stufen. Gut für *Batch* (Logs). Kern von Hadoop — aber *Spark* heute populärer (in-memory statt Disk-Roundtrips).]

== Apache Spark (2014)
Verteilt, *In-Memory*-Engine. Stärken (= MapReduce-Schwächen): iterative ML, interaktive Queries, *Batch + Streaming vereint*.
- *Unified Engine*: Spark SQL, ML (*MLlib*), *Structured Streaming*. *Catalyst*-Optimizer.
- *Driver* verteilt Tasks an *Executors*; Cluster via *K8s / YARN*. Scala-Kern; *PySpark*.
- Abstraktion *RDD → DataFrame* (`Dataset[T]` = typsicher). Spark SQL ≡ DataFrame-API.
*DataFrame*: schema-basiert, *immutable*, *lazy* (läuft erst bei *Action* `show()`/`collect()`), partitioniert/parallel. Formate: *Parquet*, ORC (spalten), JSON/Avro. ⚠ Pandas- ≠ Spark-DataFrame (gleiches Konzept, andere Impl.).

== Tool-Vergleich & Cloud
*Pandas* (eager, *single-thread*) · *Polars* (Rust, lazy+eager, multi-thread) · *DuckDB* (in-process OLAP, SQL, über RAM). Verteilt: Hadoop (legacy), Spark, Flink (stream-first). Cloud-DW: Snowflake, BigQuery, Redshift, Databricks.
#merke[Cloud (NIST): *on-demand* Zugriff auf *geteilten Pool* konfigurierbarer Ressourcen, schnell provisioniert & freigegeben. Kern = *Elastizität*; "Cloud = jemandes anderer Computer". *Con*: Ops bleibt, kein Datenschutz garantiert (*DSGVO*), *Vendor Lock-in* (keine Cloud-zu-Cloud-Standards).]

// ###########################################################################
// WEEK 06 — Big Data & Cloud (2): XaaS, Services, Raster, GEE
// ###########################################################################
= W6 · Big Data & Cloud (2): XaaS, Raster & GEE

== XaaS: IaaS / PaaS / SaaS
Kontroll-Grenze wandert vom Kunden zum Provider. Stack (unten→oben): Network · Storage · Server · VM · App · Data.
#table(
  columns: (auto, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Modell], text(weight: 700)[Provider stellt … / du verwaltest …],
  [*IaaS*], [bis Server/Storage/Netz · du: VM, App, Data],
  [*PaaS*], [+ VM/Services/Laufzeit · du: App, Data],
  [*SaaS*], [alles bis App · du: nur (Daten-)Nutzung],
)
(In-house / Hosted Deployment = mehr selbst kontrolliert als IaaS.)

== Cloud-Analytics-Services
- #t([Amazon Redshift], [seit 2013, AWS, vollverwaltet, *spaltenorientiert*; Serverless = on-the-fly-Elastizität; *WLM* (Workload Manager) priorisiert Queries.])
- #t([Snowflake], [2012, kommerziell, *cloud-native*; *Trennung Compute/Storage*; spalten-SQL (Iceberg) darunter; *Shared Nothing* (Query) über *Shared Disk* (Storage); je Gruppe eigenes *virtuelles Warehouse*; *Zero-Copy-Clone*; "*Data Lakehouse*".])
- #t([Lakehouse], [Lake + Warehouse. Offene Tabellenformate: *Iceberg* (Snowflake; ACID, Schema-Evolution, Time-Travel über Parquet) · *Delta Lake* (Databricks) · *Hudi*. Auch DuckDB + DuckLake / `pg_duckdb`.])
#merke[*Elastizität*: System passt Ressourcen *autonom* an die Last an (provisionieren/deprovisionieren) → vermeidet Über-/Unterprovisionierung. Trend 2026: nicht "Cloud-first" sondern *"Workload-first"* — welcher Workload wohin (Kosten/Performance/Recht). Auswahlkriterien: einfache Einrichtung, Elastizität (Compute/Storage *unabhängig*), Lastsegmentierung, gute SQL-Unterstützung, Spalten-Speicher, Backup.]

== Rasterdaten — Crashlektion
Raster = digitales Bild (Gitter/Grid) aus *Pixel/Voxel/Zelle* mit Zahlenwert (= *Band*); massive Mengen, teuer. Formate: GeoTIFF, HDF5, 2D-Matrix, Set of Records (x,y,Wert).
Begriffe: *Satellitenbild* · *Luftbild* (≈ senkrecht von Flugzeug) · *Orthophoto* (verzerrungsfrei, massstabsgetreu, photogrammetrisch abgeleitet).
#merke[Bildsensoren erfassen mehr als *Visible*: Near-/Mid-Infrarot → Wasser/Boden/Vegetation haben verschiedene *Reflexionskurven* → Basis der *Bildklassifizierung* (z.B. urbane Hitzeinseln). Rasteranalyse ≈ Bildverarbeitung, aber mit *Raumbezug/Metadaten* & grossen Mosaiken.]

== Google Earth Engine (GEE)
Cloud-Plattform zum Auffinden / Zugriff / Analyse von *Satellitendaten* & raumbezogenen Beobachtungen. Bietet: *90 PB* Daten (NASA/ESA, 45 J., tlw. täglich aktualisiert), massive Rechenleistung, Stat/ML-Funktionen in *JavaScript & Python*, Geo-Viz ("Maps Mashups"), Teilen ("GEE Apps"). Datasets mit *Datum + Auflösung* (SRTM Höhe 90m, CORINE Land Cover 100m, GPW Bevölkerungsdichte 1km).
#merke[GEE = *PaaS* (Function + Platform) mit aufbereiteten Daten (≈ Data Warehouse). Catch: Upload begrenzt, obligatorisches *Google-Konto* (Privacy!), keine Kostenlos-Garantie. *Nicht* = Google Earth.]
```js
var no2 = ee.ImageCollection('COPERNICUS/S5P/NRTI/L3_NO2')
  .select('NO2_column_number_density')
  .filter(ee.Filter.calendarRange(2020, 2020, 'year'))
  .mean().multiply(1e6).clip(italy);
Map.addLayer(no2, {min: 0, max: 200, palette: ['black','purple','green','red']});
```

// ###########################################################################
// WEEK 07 — Data Integration / ETL / ELT  (placeholder)
// ###########################################################################
= W7 · Data Integration — ETL / ELT
#text(fill: gray, style: "italic")[— Zusammenfassung folgt —]

// ###########################################################################
// WEEK 08 — ETL / ELT (Forts.)  (placeholder)
// ###########################################################################
= W8 · ETL / ELT (Fortsetzung)
#text(fill: gray, style: "italic")[— Zusammenfassung folgt —]

// ###########################################################################
// WEEK 09 — Data Mining / Preprocessing (1)  (placeholder)
// ###########################################################################
= W9 · Data Mining / Preprocessing (1)
#text(fill: gray, style: "italic")[— Zusammenfassung folgt —]

// ###########################################################################
// WEEK 10 — Preprocessing (2 & 3): missing data, correlation, normalization,
//           discretization, data reduction
// ###########################################################################
= W10 · Preprocessing (2 & 3) — Missing, Korrelation, Normalisierung, Diskretisierung, Reduktion

== Fehlende Daten: MCAR / MAR / MNAR
Zwei Hauptprobleme: *Effizienzverlust* (Info fehlt) + *Bias* (wenn nicht zufällig fehlend).
- #t([MCAR], [#de[missing completely at random] — Fehlen hängt von *nichts* in den Daten ab.])
- #t([MAR], [#de[missing at random] — Fehlen hängt nur von *beobachteten* Werten ab (z.B. Alter), nicht vom fehlenden Wert selbst → via Imputation behebbar.])
- #t([MNAR], [#de[missing not at random] — Fehlen hängt vom *fehlenden Wert selbst* ab → schwierig, Bias.])
#merke[„...at random" = zufällig *bedingt auf das Beobachtete*, nicht "grundlos". MAR vs MNAR: hängt's an einer *sichtbaren* Variable (MAR) oder am *verborgenen* Wert (MNAR)?]
Umgang: Zeile verwerfen · auffüllen (manuell · globale Konstante "unknown" · zentrale Tendenz Mittel/Median/Modus · Regression) · Maximum-Likelihood · ML-basiert.

== Noisy Data & Glättung (Smoothing)
*Noise* = zufälliger Fehler/Varianz im Wert (≠ Signal); korrupt, meist bedeutungslos. Entfernen oft fast unmöglich → besser *robuste* Methoden. Ansätze: *Filter* (verrauschte Instanzen erkennen + entfernen) · *Regression* (an (multiple) lineare Regression fitten) · *Smoothing by bins*.
Bsp Preis sortiert `4 8 15 21 21 24 25 28 34`, equi-depth (3/Bin):
#table(
  columns: (auto, auto, auto, auto),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Methode], text(weight: 700)[Bin 1], text(weight: 700)[Bin 2], text(weight: 700)[Bin 3],
  [Original], [4, 8, 15], [21, 21, 24], [25, 28, 34],
  [bin *means*], [9, 9, 9], [22, 22, 22], [29, 29, 29],
  [bin *boundaries*], [4, 4, 15], [21, 21, 24], [25, 25, 34],
)
*means*: jeder Wert → Bin-Mittel. *boundaries*: jeder Wert → die *nähere* der beiden Bin-Grenzen.

== Outliers
#merke[*Outlier = Teilmenge von Noise*: Wert weit weg vom Rest. Kann *echt & wertvoll* (Phänomen) oder Fehler (Typo) sein → *nicht ohne Ursachenklärung entfernen*. Faustregel: Noise → entfernen, Outlier → untersuchen.]
*Erkennung*: *parametrisch* → statistisch (Verteilung bekannt → ausserhalb Whisker; *Boxplot* univariat/1-D; multivariat schwierig wg. überlappender Verteilungen) · *nicht-parametrisch* → Distanz- / Dichte- / Clustering-basiert.
*Umgang*: *Analysieren* (oft das Ziel: Fraud/Anomalie-Erkennung) · *Löschen* (kleiner, wertloser Anteil) · *Binning* (neue Kategorie z.B. "≥300" → behält Info, gut für numerisch) · *Imputieren* (Input-Fehler → wahrscheinlichster Wert; sonst wie Missing behandeln).

== Korrelation & Redundanz
Stark korreliert ⇒ ein Attribut evtl. *redundant* (Kandidat zum Entfernen).
- #t([Numerisch], [*Pearson* $r in [-1, 1]$: ±1 stark, 0 unabhängig — misst nur *lineare* Beziehung. $r = (sum (x_i - macron(x))(y_i - macron(y))) / sqrt(sum (x_i - macron(x))^2 sum (y_i - macron(y))^2)$])
- #t([Nominal], [*χ²-Test*: beobachtet o vs erwartet e (unter Unabhängigkeit), $e = ("Zeilensumme" dot.op "Spaltensumme") / N$. $chi^2 = sum (o - e)^2 / e$. $"df" = (r - 1)(c - 1)$. Grosses $chi^2$ → abhängig.])
#merke[*Korrelation ≠ Kausalität* (Glace vs Ertrinken). $chi^2$ misst nur *Stärke* der Abhängigkeit, keine Richtung; braucht Häufigkeiten, $e >= 5$. Bsp WING/Mensa: $chi^2 approx 11.1$, $"df" = 1$, Schwelle ($alpha = 0.05$) 3.84 → abhängig.]

== Normalisierung (gleiche Gewichte)
Einheit (km→m) darf das *Gewicht* eines Attributs nicht bestimmen → wichtig für Clustering/Classification. Ziel-Range meist $[0, 1]$ oder $[-1, 1]$.
- #t([Decimal Scaling], [$v' = v / 10^j$, j kleinste ganze Zahl s.d. $max(|v'|) < 1$. *Range* $(-1, 1)$ offen (wegen $< 1$ nie ±1; Lösung schreibt $[-1, 1]$).])
- #t([Min-Max], [$v' = (v - min_A)/(max_A - min_A)$ (*linear*); für Range $[a, b]$: $dot.op (b - a) + a$. *Range* $[0, 1]$ bzw. vorgegeben $[min_R, max_R]$.])
- #t([Z-Score], [$v' = (v - mu)/sigma = (v - macron(A))/S_A$; gut bei unbekanntem min/max oder Ausreissern. Robust: $S'_A$ = mittlere *absolute* Abweichung statt $sigma$. *Range* $(-oo, oo)$ (in Std-Abw., unbeschränkt).])
#merke[*Mittel* $macron(A) = mu = 1/N sum_(i=1)^N x_i$. *Varianz* $sigma^2 = 1/N sum_(i=1)^N (x_i - macron(A))^2$; *Standardabweichung* $sigma = S_A = sqrt(1/N sum_(i=1)^N (x_i - macron(A))^2)$ (Stichprobe: Nenner $N - 1$). Robuste Variante $S'_A = 1/N sum_i |x_i - macron(A)|$ (mittlere absolute Abweichung).]

== Diskretisierung (kontinuierlich → Intervalle/Labels)
Spezialform der Datenreduktion: Rohwerte → wenige Intervall-/Konzept-Labels. Warum: einfacher/effizienter, manche Algorithmen brauchen nominal (Decision Trees), Rauschen weg.
*Binning* (Voraussetzung: sortiert; \#Bins vorab gesetzt):
- *Equidepth*: gleiche *Anzahl* Werte pro Bin.
- *Equiwidth*: gleiche *Intervallbreite* (sensibel für Ausreisser & \#Bins!).
#merke[*Bin-Grenzen* müssen *disjoint* (keine Überlappung) UND *adjacent* (keine Lücken) sein → jeder (auch unbekannte) Wert fällt in genau 1 Bin; nichts wird "fallengelassen". Cut meist auf Mittelpunkt, halb-offene Intervalle.]
Weitere: *Konzept-Hierarchien* (nominal, rekursiv) · *Histogramm-Analyse* · *Clustering* (Cluster-Zentren als Werte).

== Datenreduktion
Kleinere Repräsentation → Performance, Visualisierung, Rauschen weg. Zwei Achsen: *Dimensionalität* (Features) + *Numerosität* (Zeilen).
#merke[*Curse of Dimensionality*: mehr Features → Volumen wächst *exponentiell*, Daten werden *sparse*, alle Distanzen konvergieren → Distanz/Dichte verlieren Sinn (k-NN, Clustering leiden).]
*Numerosität — Sampling*: *SRSWOR* (ohne Zurücklegen) · *SRSWR* (mit Zurücklegen, kann mehrfach ziehen) · *Stratified* (disjunkte Strata, SRS je Stratum → repräsentativ).
*Feature Selection* (Dimensionalität):
- #t([Filter], ["unsupervised", *vor* dem ML: numerisch `PCA`/`Information Gain`, kategorisch `χ²`.])
- #t([Wrapper], ["supervised", Algorithmus als Black-Box: `Forward Selection`, `Backward Elimination`.])
Suchproblem: Selektion = Binär-Array (1=gewählt) → $2^M$ Teilmengen (M = \#Features).
#merke[*PCA*: Pareto — mit ~20 % der Variablen ~80 % der Varianz. Principal Components = *neue, voneinander unabhängige* Variablen (Linearkombination der Originalen), erklären den Grossteil der Varianz.]

// ###########################################################################
// WEEK 11 — Association Analysis  (placeholder)
// ###########################################################################
= W11 · Association Analysis & Classification (1)

== Association: Grundbegriffe
*Item* = 1 Attribut · *Itemset* = Vektor von Items (k-itemset = k Items) · *Transaction* = Sample/Instanz (boolescher Vektor) · *Rule* R: LS ⇒ RS mit LS, RS ⊆ I und LS ∩ RS = ∅.
Market-Basket-Analyse (Bier & Windeln). Limit: Regeln können *inhärent* (nutzlos), *trivial* (Pinsel & Farbe) oder *Nonsens* (Störche & Geburten) sein.

== Support, Confidence, Lift
- #t([Support], [Anteil Transaktionen mit Itemset (absolut = Anzahl). $"Supp"(X) = P(X)$, $"Supp"(X => Y) = P(X union Y)$. → *Min-Support* σ; misst Bedeutung/Häufigkeit.])
- #t([Confidence], [Zuverlässigkeit einer Regel: $"Conf"(X => Y) = "Supp"(X union Y) \/ "Supp"(X) = P(Y|X)$. → *Min-Confidence* γ.])
- #t([Lift], [Korrelationsmass: $"Lift"(X -> Y) = "Supp"(X union Y) \/ ("Supp"(X) "Supp"(Y)) = "Conf"(X -> Y) \/ "Supp"(Y)$. $= 1$ unkorreliert · $> 1$ positiv · $< 1$ negativ.])

== A-priori
2-(3-)Schritt: (0) Data-Prep · (1) alle *frequent itemsets* finden · (2) *starke* Regeln (Min-Support UND Min-Confidence gleichzeitig).
#merke[*A-priori-Property*: alle nichtleeren *Teilmengen* eines frequent Itemsets sind selbst frequent. Umkehrung: ist eine Teilmenge selten → Obermenge selten → *Pruning* der Super-Mengen.]
Ablauf: frequent 1-itemsets ($"Supp" >= σ$) → Kandidaten via "natural join" überlappender (k-1)-itemsets → Kandidaten mit seltener Teilmenge eliminieren → zählen → iterieren. Regeln: je frequent Itemset alle Kombis als Regel, Confidence rechnen, $>= γ$ behalten.
#merke[Realität: Kandidaten-*Explosion* (5000 1-itemsets → 12 Mio 2-Kandidaten) → *FP-growth* arbeitet *ohne* Kandidaten-Generierung.]
Typen: *Boolean* · *Quantitative* (Age(30-39) ∧ Income(50'-80') ⇒ …) · uni-/multi-dimensional · Multi-Level.

== Classification: Grundbegriffe
Vorhersage eines unbekannten *Klassen-Attributs* (Wertebereich = Klassen, meist binär) für eine *ungesehene* Instanz.
#merke[*Supervised* = Feedback, Trainingsdaten → Modell inferieren → auf Test anwenden (Classification). *Unsupervised* = keine Trainingsdaten (Clustering).]
Begriffe: *Instance* (Sample/Record/Tuple) · *Attribute* + *Attribute Value* · *Class Label* (Klassen-Attribut) · *Class* (Wert des Labels). Ablauf: Trainingsset → Algorithmus → *Classifier (Modell)* → auf unlabelled Test-Set → predicted labels. (Running example *Play Golf*: Outlook/Temp/Humidity/Windy → Yes/No.)

== OneR (1R)
Einfachste Regel-Methode: je Attribut eine Vorhersage-Tabelle (Attributwert → Mehrheitsklasse) bauen, *Gesamtfehler* zählen; nimm das Attribut mit *kleinstem* Fehler. Play-Golf: Outlook 4, Humidity 4, Temp 5, Windy 5 → wähle *Outlook*.

== Model Evaluation
#merke[Auf *Trainingsdaten* evaluieren = überoptimistisch → *Overfitting*. Test-Set muss *disjunkt* vom Trainingsset sein. Overfitting-Kurve: Trainfehler sinkt stetig, *Testfehler* steigt ab einem Punkt wieder.]
*Accuracy* (Recognition Rate) = Anteil korrekt klassifiziert; *Error Rate* $= 1 - "Accuracy"$. Confusion-Matrix: *TP/TN* korrekt · *FP* (Ziel vorhergesagt, real anders) · *FN* (Gegenklasse vorhergesagt, real Ziel).
#table(
  columns: (auto, 1fr),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray,
  fill: (_, y) => if y == 0 { soft },
  text(weight: 700)[Mass], text(weight: 700)[Formel · Frage],
  [Precision], [$"TP" \/ ("TP" + "FP")$ — wie *genau*? (von allen als Ziel vorhergesagten)],
  [Recall], [$"TP" \/ ("TP" + "FN")$ — wie gut *erkannt*? (= Sensitivity = TP-Rate)],
  [F-Measure], [$2 dot.op P dot.op R \/ (P + R) = 2"TP" \/ (2"TP" + "FN" + "FP")$],
  [Specificity], [$"TN" \/ ("TN" + "FP")$ — Correct Rejection Rate],
)

== Naive Bayes
Bayes: $P(A|B) = P(B|A) dot.op P(A) \/ P(B)$ (A-priori $P(A)$, A-posteriori $P(A|B)$). Ordne Instanz der Klasse mit grösster A-posteriori zu.
#merke[*Naive* Annahme: Attribute bedingt *unabhängig* → $P(T|h) = product_i P(a_i|h)$. Classifier $H_"NB" = "argmax"_h P(h) product_i P(a_i|h)$. $P(T)$ ist für alle Klassen konstant → vernachlässigbar.]
$P(h) =$ Anz. Instanzen der Klasse / Total. $P(a_k|c_i) =$ Anz. Train-Instanzen der Klasse $c_i$ mit Wert $a_k$ / Anz. aller Train-Instanzen der Klasse $c_i$.
Play-Golf $T = $[Sunny, High, Mild, True]: Yes $= 3/9 dot.op 3/9 dot.op 4/9 dot.op 3/9 dot.op 9/14 = 0.01$; No $= 2/5 dot.op 4/5 dot.op 2/5 dot.op 3/5 dot.op 5/14 = 0.034$ → normiert No $= 0.77$, Yes $= 0.23$ → *No*.

== Naive Bayes: Fallen
#merke[*Wahrscheinlichkeit 0*: ein ungesehener $P(a_i|h) = 0$ macht das *ganze Produkt 0*. Fix: *Laplace-Smoothing* $P_(L,k)(A_i = a_i) = ("Count" + k) \/ (N + k|A_i|)$ — jeder Wert (auch "unbekannt") $+k$-mal angenommen (meist $k = 1$).]
- *Missing Values* (Kohavi 1997): beim Train & Test nur Prädiktoren mit *vorhandenen* Werten nutzen. Prädiktor ignorieren wenn alle fehlen / nur 1 Kategorie; Fall ignorieren wenn Klasse oder *alle* Prädiktoren fehlen.
- *Numerische Werte*: (a) *Binning* → Intervalle/Labels · (b) *Verteilung* annehmen (normal): $f(x) = 1 \/ (sqrt(2 pi) sigma) dot.op e^(-(x - mu)^2 \/ (2 sigma^2))$, je Klasse über Mean & Std.

// ###########################################################################
// WEEK 12 — Classification  (placeholder)
// ###########################################################################
= W12 · Classification (2 & 3): Decision Trees, k-NN & Ensembles

== Decision Tree: Grundbegriffe
Klassifikationsmethode, *divide & conquer*. Diskretes Resultat → Classification; kontinuierlich → Regression. Flowchart-Baum: *Node* = Test auf Attribut · *Edge* = Testergebnis · *Root* = erster Test · *Leaf* = Klasse/Vorhersage.
*Induktion*: Trainingsset rekursiv nach Attributwerten partitionieren, bis Partitionen *pure* (nur 1 Klasse) oder Kriterium erfüllt. Unterschiede der Implementierungen: Split-Kriterium, Regression/Classification, Pruning, fehlende Daten. Kernfrage: *welches Attribut als Root* (splittet am besten)? Reihenfolge zählt.

== ID3, Entropie & Information Gain
*ID3* (Iterative Dichotomizer 3, Quinlan ~1979, Vorläufer von C4.5): *greedy*, nimmt höchsten Gain zuerst (evtl. nicht optimal); nur diskrete Werte, kein Pruning, neigt zu Overfitting.
#merke[*Informationsgehalt* (Shannon): $I = log_2(1 \/ p) = -log_2 p = log_2 N$, $N = 2^I$ — je unwahrscheinlicher, desto mehr Info ("Überraschung"); Folgen addieren. Bsp: Münze 1 bit · 2× Kopf 2 bit · Lotto 23.74 bit · Würfel-6 $= log_2 6 = 2.585$.]
*Entropie* = mittlerer Informationsgehalt: $H = E(I) = -sum_i p_i log_2 p_i$. Max bei $p = 0.5$ ($= 1$ binär), $= 0$ wenn *pur*. Bedingt: $H(Y|X) = -sum_x sum_y p(x) p(y|x) log_2 p(y|x)$.
#merke[*Information Gain* $"IG"(Y,X) = H(Y) - H(Y|X)$ → wähle Attribut mit *grösstem* IG zum Splitten ("breitester Spalt" Eltern→Kind).]
Bsp Wetter-Golf: $H("Golf") = H(5\/14, 9\/14) = 0.94$ bit. $H("Golf" | "Outlook") = 5\/14 dot.op 0.971 + 4\/14 dot.op 0 + 5\/14 dot.op 0.971 = 0.693$. $"IG" = 0.247$ bit (Overcast pur → $H = 0$).

== Pruning & mehr
#merke[*Pruning* = Äste/Teilbäume abschneiden, die Rauschen / *Overfitting* abbilden → kleinere, schnellere, verständlichere Bäume; im Schnitt besser auf *ungesehenen* Instanzen.]
- #t([Pre-Pruning], [stoppt *vor* dem Split (min leaf size · min info gain · max depth). Schwelle zu klein → riesiger Baum; zu gross → nützliche Splits verpasst.])
- #t([Post-Pruning], [*nach* dem vollen Baum Splits rückgängig (Kind-Knoten mergen, wenn Fehlerrate unter Schwelle).])
- #t([Gain Ratio], [IG bevorzugt *viele* Partitionen (Singleton-Attribut wie Name → pur aber nutzlos). Fix: $"GR"(Y,X) = "IG"(Y,X) \/ "SI"(Y,X)$ mit Split-Info $"SI" = -sum_m (|T_i|) / (|T|) log_2 (|T_i|) / (|T|)$ — bestraft viele Unterknoten.])
- #t([Split Points], [kontinuierliche Werte über Schwelle diskretisieren (Split-Point mit max IG, z.B. Temp > 82).])
- #t([Fehlende Werte], [(Train & Test) häufigsten Wert des Attributs zuweisen — oder häufigsten Wert *innerhalb derselben Klasse*.])
- #t([ID3 vs C4.5], [C4.5 = Erweiterung: kontinuierlich + diskret, fehlende Daten, *Pruning* (bottom-up), Feature-Gewichte. ID3 nur diskret, kein Pruning.])

== Nearest Neighbor / k-NN
Idee: neue Instanz bekommt Klasse der *ähnlichsten* bekannten Instanz; *k-NN* nutzt die k ähnlichsten (robuster als k=1). *Instance-based / lazy*: kein Modell gebaut, Trainingsdaten gespeichert, Rechnung erst bei Klassifikation.
#merke[Ähnlichkeit = *Distanz* (kleiner = ähnlicher): *Manhattan* oder *Euklidisch* — Wahl ist kritisch. *Skalierung wichtig*: Age in Tagen vs Jahren verzerrt → *normalisieren*!]
- Voraussetzung: genug Beispiele · ≤ 20 Attribute · alle ordinal/kardinal (auf $RR^n$ abbildbar).
- *Pro*: einfach, Training *schnell* (kein Modell), keine Info verloren, auch Regression. *Con*: *langsam beim Klassifizieren*, speicherbasiert, anfällig für *irrelevante Attribute*.
- *IDW* (inverse distance weighting): Nachbarn nach *inversem Quadrat* der Euklid-Distanz gewichten (nähere zählen mehr).

== Decision Boundaries
Trennen den Feature-Raum in Regionen (= Klassen). Können Linien oder *komplexe Konturen* sein, auch *fuzzy* (mit Wahrscheinlichkeit). *Stark abhängig von den Modell-Parametern* (z.B. k in k-NN).

== Bias vs Variance
#merke[*Bias* = Abweichung der mittleren Vorhersage von der Wahrheit → hoher Bias = *Underfitting*. *Variance* = Streuung der Vorhersage → hohe Varianz = *Overfitting*. Einfaches Modell (wenige Parameter): hoher Bias, tiefe Varianz; komplexes: tiefe Bias, hohe Varianz → *Tradeoff*, Balance finden.]

== Ensemble-Methoden
Mehrere *weak learners* trainieren und kombinieren → genauere/robustere Modelle.
- #t([Bagging], [#de[Bootstrap Aggregation, Breiman 1994] — senkt *Varianz*. Bootstrap-Samples (*mit* Zurücklegen) → ~unabhängige Sets → weak learner je Sample → aggregieren via *Majority Vote* (hard) / Mittel (soft). Bagging mit Decision Trees = *Random Forest*.])
- #t([Boosting], [#de[AdaBoost] — senkt *Bias* + Varianz. *Sequenzielle* Modelle auf *gewichtetem* Trainingsset (Start gleich); falsch klassifizierte bekommen *mehr Gewicht*; Kombination via *weighted-majority* (Modell-Gewicht ~ Performance).])
- #t([Stacking], [senkt Bias + Varianz. Mehrere *Base-Learner* (Level-0, versch. Algorithmen) → deren Vorhersagen sind *Input* für einen *Meta-Learner* (Level-1).])

// ###########################################################################
// WEEK 13 — Clustering (Part 1 & 2)
// ###########################################################################
= W13 · Clustering (1 & 2): Distanzmasse, k-Means/k-Medoid, Hierarchisch

== Grundbegriffe Clustering
*Unsupervised Learning*: physische/abstrakte Objekte in Klassen ähnlicher Objekte gruppieren — Entdeckung von *Ähnlichkeitsstrukturen*, ohne vorgegebene Labels (vs. Classification = supervised). Partitioniere Datenset in Teilmengen #de[Cluster], die einen gemeinsamen Trait teilen, meist über ein *Distanzmass*.
#merke[*Cluster* = Teilmenge von Objekten, die (a) *untereinander möglichst ähnlich* (max. Intra-Cluster-Ähnlichkeit) und (b) *zu anderen Clustern möglichst unähnlich* (min. Inter-Cluster-Ähnlichkeit) sind.]
- *Ziele*: Gruppen ähnlicher Objekte / Konzentrationen finden · Einblick in Datenverteilung (z.B. Kundensegmente) · Eigenschaften einzelner Cluster · Cluster für Detailanalyse wählen · *Preprocessing* für andere Mining-Algorithmen (Klassen definieren).
- *Anwendungen*: Tier-/Pflanzentaxonomie · Genome · Kundensegmentierung (Umsatz, Geo, Web-Verhalten) · Versicherung (Risiko-Gruppen). Bsp: Cluster nach *Kriterium* — gleiche Tiere ergeben je nach Kriterium (Fortpflanzung vs. Lunge) andere Cluster.
- *Natural grouping* (Gestalt): Proximity · Similarity · Common Fate · Common Region — der Mensch gruppiert intuitiv.

== Clustering-Prozess & Ansätze
#merke[Pipeline: *Attribute Selection* → *Proximity Calculation* (Metrik, Distanzmatrix) → *Cluster Algorithm* (Outliers, Anzahl Cluster k) → *Interpretation* (Varianz).]
Ziel formal: "Konstruiere eine Partition von $n$ Objekten in $k$ Cluster." *Ansätze*: Partitioning · Hierarchical · Model-based · Density-based · Mixes.

== Distanzmasse — numerische Attribute
#merke[Eigenschaften eines Distanzmasses: $0 <= d_(i j) <= 1$ (normiert) · $d_(i j) = d_(j i)$ (symmetrisch) · $d_(i j) = 0 <=> i = j$. Kleinere Distanz = ähnlicher; Rechnung *darf nicht von Masseinheit abhängen* → ggf. normalisieren.]
- #t([Manhattan (L1)], [$d_(i j) = sum_(a in A) |x_(i a) - x_(j a)|$ — Summe der Beträge ("Häuserblock").])
- #t([Euklidisch (L2)], [$d_(i j) = sqrt(sum_(a in A) |x_(i a) - x_(j a)|^2)$ — Luftlinie.])
- #t([Minkowski (Lr)], [$d_(i j) = (sum_(a in A) |x_(i a) - x_(j a)|^r)^(1\/r)$ — verallgemeinert: $r=1$ Manhattan, $r=2$ Euklid.])
- #t([Weitere], [Pearson-Korrelation, Canberra, Mahalanobis.])
*Data Matrix* (Objekt × Attribut) → *Distance Matrix* (Objekt × Objekt, symmetrisch, Diagonale 0). Bsp p1(0,2) p2(2,0) p3(3,1) p4(5,1):
#table(
  columns: (auto, auto, auto, auto, auto),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray, align: center,
  fill: (_, y) => if y == 0 { soft },
  [*L1 \/ L2*], [p1], [p2], [p3], [p4],
  [p1], [0], [4 \/ 2.83], [4 \/ 3.16], [6 \/ 5.10],
  [p2], [—], [0], [2 \/ 1.41], [4 \/ 3.16],
  [p3], [—], [—], [0], [2 \/ 2],
  [p4], [—], [—], [—], [0],
)

== Partition-based Clustering
Partition in *feste* Anzahl Teilmengen: jede ≥ 1 Instanz · jede Instanz in *genau* 1 Teilmenge. Instanzen *iterativ* umverteilen, bis Qualitätskriterium erfüllt. Bekannteste: *k-Means*, *k-Medoid* #de[PAM, Partition Around Medoids].

== k-Means
Partitioniert $N$ Punkte in $K$ disjunkte Cluster $S_j$, minimiert *Sum-of-Squares*:
#merke[Kostenfunktion $J = sum_(j=1)^K sum_(n in S_j) |x_n - mu_j|^2$ ($mu_j$ = geometrischer Schwerpunkt/Centroid von $S_j$).]
*Ablauf*: (1) $k$ wählen ($k < N$, natürliche Zahl). (2) $k$ Instanzen *willkürlich* als initiale Centers. (3) repeat: jede Instanz dem *nächsten* Center zuordnen → wenn *keine* Umverteilung mehr: Exit → sonst Mittel jedes Clusters als *neues* Center.
- *NP-hard* für Dimension $d >= 2$; für $d = 1$ polynomiell lösbar. Beste Lösung in Polyzeit unmöglich → simpler iterativer Algo, konvergiert oft schnell, findet aber nur *lokales Optimum*.
- Cluster-Centers müssen *keine* echte Beobachtung sein. *Wahl der Startpunkte* hat grossen Einfluss aufs Resultat.
#merke[*Assessment k-Means*: am besten für *kompakte, distinkte, kugelförmige* Cluster · stark abhängig von Initialisierung ($k$ + Startpunkte) · konvergiert leicht, evtl. lokales Optimum · *schnell* auch bei grossen Daten · *stark von Outliers verzerrt* (Center wandert Richtung Outlier).]

== k-Medoid (PAM)
*Medoid* statt Mittel → *robuster gegen Outliers*; nutzt *Manhattan*-Distanz. Center ist *immer eine echte Instanz* ("zentralste"). Iterativ Center durch andere Instanz ersetzen, *nur wenn* Allokationsfehler sinkt.
#merke[Kostenfunktion (Total-Error) $E = sum_(j=1)^k sum_(p in C_j) |p - c_j|$ — $C_j$ = Cluster $j$ mit Center $c_j$, $p$ = Nicht-Center-Instanz.]
*Ablauf*: $k$ wählen → $k$ Center willkürlich → repeat: jede Instanz dem nächsten Center zuordnen (keine Umverteilung → Exit); für jeden Cluster & jede Nicht-Center-Instanz Swap-Kosten = $E_"nach" - E_"vor"$ berechnen → Center mit der Instanz tauschen, die die *geringsten* Kosten bringt, falls Kosten $< 0$.

== Distanzmasse — nicht-numerische Attribute
Wahl des Masses nach *Attributtyp* (nominal/ordinal/kardinal) + *zugrundeliegender Verteilung*.
- #t([Nominal — Hamming], [$D_H = sum_(i=1)^k |x_i - y_i|$ zählt die Attribute, in denen sich Objekte *unterscheiden* (+1 je Unterschied). Normiert: $d(x,y) = D_H \/ n$, liegt in $[0,1]$.])
- #t([Binär], [Werte zu 0/1, Kontingenztabelle: $a$=(1,1), $b$=(1,0), $c$=(0,1), $d$=(0,0), $p = a+b+c+d$.])
#merke[*Symmetrisch* (z.B. Geschlecht): $d = (b+c)/(a+b+c+d)$. \ *Asymmetrisch/skewed* (z.B. Corona-Test): seltenerem Wert die 1 geben, *Jaccard*-Distanz $d = (b+c)/(a+b+c)$ — die (0,0)-Treffer $d$ werden *unterdrückt*.]
- #t([Ordinal], [Spearman-, Kendall-Distanz. *Normalized Rank Transform*: Wert → Rang $r in [1,R]$, normieren $r_N = (r-1)/(R-1)$ auf $[0,1]$, dann numerisches Mass anwenden.])

== Hierarchical Clustering
Beliebt & intuitiv. *Ablauf*: Proximities berechnen (Distanzmatrix oder Rohdaten) → jede Beobachtung *eigener* Cluster → wiederhole: zwei *nächste* Cluster finden & *mergen* → bis *ein* Cluster bleibt. Kernoperation = Proximität zweier Cluster → *Linkage-Kriterium*.
- #t([Agglomerativ], [*bottom-up*: sukzessive ähnliche Cluster mergen (Standard).])
- #t([Divisiv], [*top-down*: alles in einem Cluster, sukzessive splitten — in der Praxis *selten*.])
#merke[*Dendrogramm* = Baum, der die Merge-/Split-Sequenz zeigt. *Horizontaler Schnitt* partitioniert in Cluster: Schnitt *oben* → *wenige* Cluster, weniger Intra-Ähnlichkeit; Schnitt *unten* → *mehr* Cluster, mehr Intra-Ähnlichkeit.]

== Fusion Methods / Linkage-Kriterien
Berechnen die Ähnlichkeit *zweier Cluster* (zum Mergen) — jede mit Vor-/Nachteilen.
- #t([Single (MIN)], [#de[Nearest-Neighbor] — *nächstes* Punktepaar über die Cluster. Trennt nicht-elliptische Formen (solange Lücke nicht klein); scheitert bei *Rauschen* dazwischen; neigt zu *Chaining*.])
- #t([Complete (MAX)], [*fernstes* Punktepaar. Gut bei Rauschen; vermeidet Chaining, leidet aber an *Crowding*; *bricht grosse Cluster* auf.])
- #t([Average], [#de[Group Average] — Mittel *aller* Punktpaar-Distanzen. Gut bei Rauschen; *biased Richtung globuläre* Cluster.])
- #t([Centroid], [Ähnlichkeit der beiden *Centroids*. In der Praxis wenig genutzt.])
- #t([Ward], [minimiert den Anstieg der *Within-Cluster-Varianz* beim Merge. $W(C) = sum_(x in C) |x_i - mu_C|^2$; merge das Paar mit *kleinstem* Anstieg $Delta W = W(C) - (W(A) + W(B))$.])

// ###########################################################################
// WEEK 14 — Clustering (Part 3 & 4): GMM/EM, DENCLUE, Validation
// ###########################################################################
= W14 · Clustering (3 & 4): Model-/Density-based, Validierung

== Model-based: Gaussian Mixed Model (GMM)
*Recap k-Means*: Cluster-Membership *hart* — Instanz gehört zu *genau einem* Cluster (Wahrscheinlichkeit 1 innerhalb Distanz vom Center, sonst 0), feste Grenzen.
#merke[*GMM*: optimiert den Fit zwischen Daten & einem *mathematischen Modell*. Membership = *Wahrscheinlichkeit* (weich): jede Instanz gehört zu *jedem* Cluster mit unterschiedlicher Wahrscheinlichkeit, *keine* strikten Grenzen. Membership folgt einer *Normalverteilung* (Gauss-Glocke) um das Center — weder 0 noch 1.]
Gelöst via *EM-Algorithmus* (Expectation-Maximization).

== EM-Algorithmus
#merke[(1) Initial *k* Verteilungskurven raten = das Modell (zufällige $mu$, $sigma$). (2) Iterativ 2 Schritte bis Konvergenz: \ *E-Step* (Expectation): "erwartete" Cluster-Memberships als Wahrscheinlichkeiten berechnen. \ *M-Step* (Maximization): Modellparameter ($mu$, $sigma$) neu schätzen (Memberships verfeinern).]
- *Maximum-Likelihood-Funktion*: beschreibt die Wahrscheinlichkeit, dass Instanzen zu Clustern gehören. Algorithmus endet, wenn die ML-Funktion *nicht mehr steigt*.
- Wir maximieren $p(A|x_i)$ (Wahrsch., dass $x_i$ zu Cluster A) — via *Bayes*: $p(A|x_i) = (p(x_i|A) dot.op p(A)) / (p(x_i))$. $p(A)$ = Anteil von A am Gesamtset.
- Über *alle* Cluster & *alle* Instanzen → Gesamt-Fit: $L = product_i (p(A) dot.op p(x_i|A) + p(B) dot.op p(x_i|B) + ...)$
- *Bad fit*: Cluster zu *breit* (sollte gesplittet werden) · zu *schmal* · *schlecht platziert* → tiefer Beitrag.
#table(
  columns: (auto, auto, auto),
  inset: (x: 2.5pt, y: 1.8pt), stroke: 0.3pt + gray, align: left,
  fill: (_, y) => if y == 0 { soft },
  [*Aspekt*], [*k-Means*], [*EM*],
  [Parameter], [Mittel $m$], [Center $mu$ + Std $sigma$],
  [Membership], [diskret], [Wahrsch.],
  [Stop-Krit.], [keine Umvert.], [ML steigt nicht],
)
#merke[Beide schätzen die Startwerte *willkürlich* und verbessern iterativ. *Vorteile EM*: liefert Anhalt für *Anzahl Cluster k* · *robust gegen Outliers*.]

== Density-based: DENCLUE
*Idee*: Cluster entstehen, wo Instanzen *dicht* (nah beieinander) sind. Viele Nachbarn in vordefinierter Distanz → Cluster; sehr wenige → *Outlier*, kein Cluster.
- Jede Instanz hat eine *Influence-Funktion*; Einfluss ist am Ort der Instanz hoch und *nimmt mit Distanz ab*. Einfluss an einem Punkt = *Summe aller* Influence-Funktionen dort.
#merke[2 Kontrollparameter: \ *$sigma$* steuert die *Reichweite* der Influence-Funktion — höheres $sigma$ → mehr *Überlapp*. \ *$xi$* (xi) = *Schwellwert* ("Wasserpegel"): nur Gebiete mit genug Einfluss ragen heraus & zeigen Cluster — höheres $xi$ → *kleinere* Cluster-Flächen.]
- *Influence-Funktionen*: Gauss $f_"Gauss"(x,y) = e^(-d(x,y)^2 / (2 sigma^2))$ (Glocke) · Square-Wave $f_"Square"(x,y) = cases(0 quad d(x,y) > sigma, 1 quad "sonst")$.
- *Cluster* = zusammenhängende Fläche, wo Einfluss den $xi$-Schwellwert übersteigt → *beliebige Formen* (auch mit "Loch"), nicht kugelförmig.
- *Robust gegen Rauschen* (Outlier-Einfluss bleibt unter $xi$). Aber: $sigma$ & $xi$ müssen *gesetzt* werden, *keine* automatische Bestimmung. (Tuning-Bsp: $sigma$ zu klein → Archipel; zu gross → 1 Riesencluster.)

== Cluster-Validierung
#merke[*Internal*: nutzt nur Infos aus dem Clustering selbst (Compactness, Connectedness, Separation); bleiben Muster stabil? · *External*: Vergleich mit *extern bekanntem* Resultat (Domänenwissen) · *Relative*: anderes Verfahren / andere Parameter → ähnliche Muster?]
*Validity-Measures* (kombinieren *Compactness* + *Separation*): Average Cluster Density · BIC · Davies-Bouldin · Silhouette · Dunn · NIVA.
- #t([Compactness], [Instanzen *innerhalb* eines Clusters nah beisammen (Intraclass-Ähnlichkeit hoch). *Cluster Density* = mittlere Distanz zum Center $1/n sum_(i=1)^n (x_i - c)$; *Varianz* $sum_(i=1)^n (x_i - c)^2$ (tief → konzentriert).])
- #t([Separation], [Cluster *weit auseinander* (Interclass-Unähnlichkeit hoch). Gemessen via Linkage: *Single* (nächste), *Complete* (fernste), *Average* (Mittel aller Paare), *Distance of Centers*.])
#merke[*Elbow / "Knee"*: Average Cluster Density $1/m sum_(j=1)^m (1/n_j sum_(i=1)^(n_j) (x_(i j) - c_j))$ über versch. $k$ plotten (k-Means) → der *Knick* in der Kurve markiert das *Cluster-Optimum* (gutes $k$).]

== Ausblick (was wir nicht gesehen haben)
Kurzüberblick weiterer Methoden — meist nicht prüfungsrelevant im Detail, aber zur Einordnung:
- #t([Forecasting / Time Series], [Zukunft aus historischen Daten vorhersagen. *Qualitativ* (Meinungen, bei dünner Datenlage) vs *quantitativ* (Modell auf historischen Daten). *Time Series* nutzt Vergangenheit einer Zielvariable (data-driven), *kausale/Regressionsmodelle* nutzen Prädiktoren $Y = f(X_1, ..., X_n)$. Notation $F_t$ = Forecast für $t$. Horizonte: kurz (1–2) / mittel (5–10) / lang (10+). Komponenten: *Trend* + *saisonal* + *zufällig*.])
- #t([Regression], [*lineare* Gerade durch Punkte (Bsp IQ→Note); bei *diskreter* Zielvariable (0/1) → logistische "Switch"-Kurve statt Gerade.])
- #t([Weitere], [Accuracy-Boosting · *Genetic Algorithms* (Modelle "evolvieren") · Graph-/Link-Mining · Spatial Data Mining · Text-/Web-Mining (unstrukturiert, Information Retrieval).])
#merke[*Es gibt keine Data-Mining-"Maschine", die das automatisch macht* — Methodenwahl, Vorverarbeitung & Interpretation bleiben menschliche Aufgabe (vgl. CRISP-DM, iterativ).]
