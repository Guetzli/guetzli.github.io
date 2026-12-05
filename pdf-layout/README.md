# PDF-Layout

PDF-Seiten und Scans neu gestalten, ohne den Inhalt zu verändern: gerade drehen, Grösse angleichen,
ausrichten, Ränder säubern, Ausschnitte verschieben, Seiten teilen und ordnen, als A4-PDF speichern.
Entstanden für Musiknoten. Eine statische HTML-Seite (`index.html`), die Verarbeitung läuft vollständig im Browser.

## Verwendung

Online: https://guetzli.github.io/pdf-layout/

Lokal:

1. `index.html` im Browser öffnen (kein Server nötig).
2. Internetverbindung beim ersten Laden, da `pdf.js` und `pdf-lib` von cdnjs geladen werden.

## Technik

- Reines HTML, CSS und JavaScript, keine Build-Schritte
- Bibliotheken: [pdf.js](https://mozilla.github.io/pdf.js/) 3.11.174, [pdf-lib](https://pdf-lib.js.org/) 1.17.1
