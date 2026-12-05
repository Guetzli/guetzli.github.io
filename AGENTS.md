# AGENTS.md – Hinweise für die Arbeit an guetzli.github.io

Diese Datei ist das gemeinsame Gedächtnis für Sessions mit KI-Agenten (Claude Code u. a.), auf jedem Rechner.
Wichtige Erkenntnisse, Entscheidungen und offene Punkte gehören **hierher (ins Repo)**,
nicht in ein lokales Agenten-Memory: Der User arbeitet auf mehreren Rechnern.

## Zweck und Aufbau
- Dieses Repo ist die GitHub-Pages-Hauptseite https://guetzli.github.io/ und die Sammlung der Web-Tools,
  die dort veröffentlicht werden: **ein Tool pro Unterordner**, erreichbar unter `guetzli.github.io/<ordner>/`.
- `index.html` (Wurzel) = Einstiegsseite. Sie baut die Liste im Browser über die GitHub-API (ohne Anmeldung) auf:
  - eigene Repos mit aktivem Pages und Topic `pages-menu` (Symbol Buch) und
  - Unterordner dieses Repos mit eigener `index.html` (Symbol Ordner). Beschreibung aus
    `<meta name="description">` der `index.html`, Datum aus dem letzten Commit im Ordner. Ausgelassen: Ordner mit
    «.» oder «_» am Anfang, ohne `index.html` oder mit `<meta name="pages-menu" content="hide">`.
  - Gibt es ein Repo mit gleichem Namen wie ein Unterordner, wird nur der Unterordner gezeigt.
  - Pro Aufruf 2 + Anzahl Unterordner API-Anfragen; GitHub erlaubt ohne Anmeldung 60 pro Stunde und IP.
- Tools:
  - `pdf-layout/` – PDF-Seiten neu gestalten (drehen, Grösse, ausrichten, Ränder, Ausschnitte, A4-Export).
    Details: `pdf-layout/AGENTS.md`. Bis 2026-12 eigenes Repo «IoTools» (Historie hier übernommen).
  - `OevAbfahrtsanzeige1/` – ÖV-Abfahrtsanzeige (eine `index.html`, Daten von transport.opendata.ch).
    Bis 2026-12 eigenes Repo «OevAbfahrtsanzeige1» (Historie hier übernommen); Ordnername = alter Reponame,
    damit die Adresse gleich bleibt.
- Solange ein altes Repo mit gleichem Namen noch Pages hat, liefert GitHub dessen Seite statt des Unterordners aus.
- Neues Tool: Unterordner mit eigener `index.html` samt `<meta name="description" content="…">` (und bei Bedarf
  `README.md`, `AGENTS.md`), Eintrag in der Tabelle in `README.md`. Die Einstiegsseite findet es von selbst.

## Sprache und Stil
- Kommunikation, Kommentare im Code und Commit-Messages auf **Deutsch**
  (Schweizer Schreibweise: «ss» statt «ß», Anführungszeichen «…»).
- Commit-Messages kurz, Stil «Bereich: was geändert», z. B. `pdf-layout: Export …`.

## Git und Deployment
- Direkt auf `main` committen, kein Branch, kein PR.
- **Nicht nach jedem Commit pushen**: Änderungen erst lokal sammeln und bereinigen,
  dann alles miteinander pushen, wenn der User dazu auffordert.
- **Jeder Push auf `main` wird sofort deployed**: GitHub Pages (Ablauf «pages build and deployment»,
  ohne eigenen Workflow im Repo, Jekyll aktiv).
- Pages lässt Seiten bis 10 Minuten im Browser zwischenspeichern: nach dem Deploy mit Ctrl+F5 neu laden.
- Das Repo ist **öffentlich**: keine persönlichen Daten, Secrets oder privaten Dateien unverschlüsselt committen.
- Kein `.nojekyll` anlegen: Jekyll sorgt dafür, dass Ordner mit Punkt (`.secrets/`) nicht ausgeliefert werden.

## Private Notizen (git-crypt)
- Alles, was nicht öffentlich sein muss (lokale Pfade, Testdateien, rechnerspezifische Details), steht in
  **`.secrets/NOTIZEN.md`**. Zu Beginn einer Session lesen, falls entsperrt; neue private Infos dort nachführen.
- `.secrets/` ist per git-crypt verschlüsselt im Repo (`.gitattributes`).
- Der git-crypt-Schlüssel liegt passphrase-geschützt (age) als `git-crypt-key.age` im Repo-Root. Pro Rechner
  einmalig `bin\secrets-unlock.cmd` bzw. `bin/secrets-unlock.sh` ausführen (Passphrase nur im eigenen
  Terminal eingeben). Den Klartext-Schlüssel nie committen.
- Vor jedem Commit unter `.secrets/`: `git-crypt status` prüfen, alles dort muss `encrypted` sein.
  Verschlüsselte Dateien lassen sich nicht mergen (bei Konflikt eine Seite wählen).
- Ist `.secrets/NOTIZEN.md` nicht lesbar (Datensalat), ist der Klon nicht entsperrt: den User fragen.

## Laufender Umzug IoTools → pdf-layout und OevAbfahrtsanzeige1 (Stand 2026-12-05)
1. Erledigt (lokal committet): Historie von IoTools per `git subtree` nach `pdf-layout/` übernommen, repoweite
   Dateien (AGENTS.md, .secrets, bin, git-crypt-key.age, .gitattributes, .gitignore) in die Wurzel verschoben,
   Einstiegsseite um Unterordner-Tools ergänzt. Keine Weiterleitung von der alten Adresse `/IoTools/` (bewusst, nicht nötig).
   Ebenso Repo OevAbfahrtsanzeige1 per `git subtree` nach `OevAbfahrtsanzeige1/` übernommen (gleiche Adresse).
2. Offen: pushen (auf Aufforderung), dann https://guetzli.github.io/pdf-layout/ und die Einstiegsseite testen.
3. Offen: Repos IoTools und OevAbfahrtsanzeige1 auf GitHub löschen (macht der User, Settings → Danger Zone),
   erst nach Push und Test. Danach https://guetzli.github.io/OevAbfahrtsanzeige1/ testen (kommt jetzt aus dem
   Unterordner) und die lokalen Ordner der alten Repos entfernen.
4. Danach diesen Abschnitt löschen.
