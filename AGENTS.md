# AGENTS.md – Hinweise für die Arbeit an IoTools

Diese Datei ist das gemeinsame Gedächtnis für Sessions mit KI-Agenten (Claude Code u. a.), auf jedem Rechner.
Wichtige Erkenntnisse, Entscheidungen und offene Punkte gehören **hierher (ins Repo)**,
nicht in ein lokales Agenten-Memory: Der User arbeitet auf mehreren Rechnern.

## Sprache und Stil
- Kommunikation, Kommentare im Code und Commit-Messages auf **Deutsch**
  (Schweizer Schreibweise: «ss» statt «ß», Anführungszeichen «…»).
- Commit-Messages kurz, Stil «Bereich: was geändert», z. B. `Export «Wie Quelle»: …`.

## Git und Deployment
- Direkt auf `main` committen, kein Branch, kein PR.
- **Nicht nach jedem Commit pushen**: Änderungen erst lokal sammeln und bereinigen,
  dann alles miteinander pushen, wenn der User dazu auffordert (jeder Push wird deployed).
- **Jeder Push auf `main` wird sofort deployed**: GitHub Pages (Ablauf «pages build and deployment»,
  ohne eigenen Workflow im Repo) → https://guetzli.github.io/IoTools/
- Pages lässt die Seite bis 10 Minuten im Browser zwischenspeichern: nach dem Deploy mit Ctrl+F5 neu laden.
- Das Repo ist **öffentlich**: keine persönlichen Daten, Secrets oder privaten Dateien committen.

## Private Notizen (git-crypt)
- Alles, was nicht öffentlich sein muss (lokale Pfade, Testdateien, rechnerspezifische Details), steht in
  **`.secrets/NOTIZEN.md`**. Zu Beginn einer Session lesen, falls entsperrt; neue private Infos dort nachführen.
- `.secrets/` ist per git-crypt verschlüsselt im Repo (`.gitattributes`). GitHub Pages (Jekyll) liefert
  Ordner mit Punkt nicht aus.
- Der git-crypt-Schlüssel liegt passphrase-geschützt (age) als `git-crypt-key.age` im Repo-Root, gleiches
  Verfahren wie im Repo AiWorkbench. Pro Rechner einmalig `bin\secrets-unlock.cmd` bzw. `bin/secrets-unlock.sh`
  ausführen (Passphrase nur im eigenen Terminal eingeben). Den Klartext-Schlüssel nie committen.
- Vor jedem Commit unter `.secrets/`: `git-crypt status` prüfen, alles dort muss `encrypted` sein.
  Verschlüsselte Dateien lassen sich nicht mergen (bei Konflikt eine Seite wählen).
- Ist `.secrets/NOTIZEN.md` nicht lesbar (Datensalat), ist der Klon nicht entsperrt: den User fragen.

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
- Vektor-PDFs aus Sibelius 20.12 (Offenbach, «Le voyage dans la lune», Ouverture): Stimmen 709×1001 pt
  (13–15 Seiten), Partitur A3 (78 Seiten); alle enthalten nur dieselben 8 kleinen Bilder (≤ 244×96 px).
  Nicht im Repo; Ablageort siehe `.secrets/NOTIZEN.md`.
- Prüfen eines Exports mit den Poppler-Werkzeugen: `pdfimages -list <datei.pdf>` zeigt Pixelgrösse und dpi
  der Seitenbilder; `pdfinfo` zeigt Seitengrösse und Erzeuger.

## Offene Punkte
- Fix für Vektor-PDFs (300 dpi) im Browser vom User noch nicht bestätigt.
- Idee, noch nicht umgesetzt: Vektorseiten mit höherer Auflösung oder als PNG statt JPEG 95 % exportieren,
  damit Notenlinien schärfer bleiben (oder als 1-Bit, da Noten meist schwarz-weiss sind).
