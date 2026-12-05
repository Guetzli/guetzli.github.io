# AGENTS.md – pdf-layout

Tool unter https://guetzli.github.io/pdf-layout/. Allgemeines (Git, Deployment, git-crypt): `../AGENTS.md`.
Bis 2026-12 eigenes Repo «IoTools» (Titel damals «Notenscan-Nachbearbeitung»); entstanden für Musiknoten,
gedacht für beliebige PDFs und Scans. Es verändert nur die Gestaltung der Seiten, nicht den Inhalt.

## Aufbau
- Alles steckt in `index.html` (HTML, CSS, JS), keine Build-Schritte, keine Abhängigkeiten ausser
  pdf.js 3.11.174 und pdf-lib 1.17.1 von cdnjs.
- Seiten haben eine Vorschau (`p.prev`, langes Mass `PREV_LONG` = 2200 px) für Anzeige und Analyse.
  Der Export lädt die Originaldaten (`p.src`) neu in voller Auflösung (`loadSource`).
- Export (`exportPage`) läuft parallel in bis zu 4 Strängen; Zeichnen und Kodieren in Workern
  (OffscreenCanvas, `makeRenderWorker`), die dieselben Zeichenfunktionen nutzen wie der Hauptthread.
- Export-Modi: «Wie Quelle» (`auto`: PNG bei verlustfreien Quellen, 1-Bit/Flate bei Schwarz-Weiss-PDFs,
  sonst JPEG 95 %), «Verlustfrei (PNG)», «Verkleinert» (dpi und JPEG-Qualität wählbar).

## Auflösung von PDF-Seiten beim Export (`pdfImageInfo`, `loadSource`)
- `pdfImageInfo` liest die Bild-Wörterbücher direkt aus den PDF-Bytes (schnell, ohne pdf.js-Operatorlisten,
  die jedes Bild dekodieren würden) und liefert die Bildgrössen `imgs` und `bilevel`.
- Ein Bild bestimmt die Rasterauflösung nur, wenn es nach einem ganzseitigen Scan aussieht:
  Seitenverhältnis wie die Seite (±12 %, auch gedreht) und mindestens 100 dpi.
- Sonst gilt die Seite als **Vektor-PDF** und wird mit **300 dpi** gerastert.
- Hintergrund (Fix 2026-12-04): Vorher galt einfach die grösste Bildbreite im PDF. Vektor-Noten aus Sibelius
  enthalten nur kleine Grafiken (≤ 244 px), dadurch wurden ganze Seiten mit ca. 30 dpi exportiert.

## Testdateien
- Vektor-PDFs aus Sibelius 20.12 (Notenstimmen und Partitur): Stimmen 709×1001 pt
  (13–15 Seiten), Partitur A3 (78 Seiten); alle enthalten nur dieselben 8 kleinen Bilder (≤ 244×96 px).
  Nicht im Repo; Ablageort siehe `../.secrets/NOTIZEN.md`.
- Prüfen eines Exports mit den Poppler-Werkzeugen: `pdfimages -list <datei.pdf>` zeigt Pixelgrösse und dpi
  der Seitenbilder; `pdfinfo` zeigt Seitengrösse und Erzeuger.

## Offene Punkte
- Fix für Vektor-PDFs (300 dpi) im Browser vom User noch nicht bestätigt.
- Idee, noch nicht umgesetzt: Vektorseiten mit höherer Auflösung oder als PNG statt JPEG 95 % exportieren,
  damit Notenlinien schärfer bleiben (oder als 1-Bit, da Noten meist schwarz-weiss sind).
- Der Export heisst noch `noten-a4.pdf` (aus der Noten-Zeit); allenfalls neutraler benennen.
