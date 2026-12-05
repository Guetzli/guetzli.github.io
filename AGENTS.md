# AGENTS.md – Hinweise für die Arbeit an guetzli.github.io

Diese Datei ist das gemeinsame Gedächtnis für Sessions mit KI-Agenten (Claude Code u. a.), auf jedem Rechner.
Wichtige Erkenntnisse, Entscheidungen und offene Punkte gehören **hierher (ins Repo)**,
nicht in ein lokales Agenten-Memory: Der User arbeitet auf mehreren Rechnern.

## Zweck und Aufbau
- Dieses Repo ist die GitHub-Pages-Hauptseite https://guetzli.github.io/ und die Sammlung der Web-Tools,
  die dort veröffentlicht werden: **ein Tool pro Unterordner**, erreichbar unter `guetzli.github.io/<ordner>/`.
- `index.html` (Wurzel) = Einstiegsseite, **statisch** (bewusst, ohne GitHub-API): Liste der Tools in Unterordnern
  (Symbol `#i-dir`) und allfälliger eigener Repos mit Pages (Symbol `#i-repo`), alphabetisch.
  **Bei jedem neuen, umbenannten oder gelöschten Tool oder Repo von Hand nachführen.**
  Bis 2026-12 wurde die Liste dynamisch über die GitHub-API gebaut (Topic `pages-menu`); verworfen, weil unnötig
  (API-Grenze 60 Anfragen/Stunde ohne Anmeldung). Das Topic `pages-menu` hat keine Wirkung mehr.
- Tools:
  - `pdf-layout/` – PDF-Seiten neu gestalten (drehen, Grösse, ausrichten, Ränder, Ausschnitte, A4-Export).
    Details: `pdf-layout/AGENTS.md`. Bis 2026-12 eigenes Repo «IoTools» (Historie hier übernommen).
  - `OevAbfahrtsanzeige1/` – ÖV-Abfahrtsanzeige (eine `index.html`, Daten von transport.opendata.ch).
    Bis 2026-12 eigenes Repo «OevAbfahrtsanzeige1» (Historie hier übernommen); Ordnername = alter Reponame,
    damit die Adresse gleich bleibt.
- Hat ein eigenes Repo mit gleichem Namen wie ein Unterordner Pages, liefert GitHub dessen Seite statt des Unterordners aus.
- Neues Tool: Unterordner mit eigener `index.html` (und bei Bedarf `README.md`, `AGENTS.md`), Eintrag in der
  Einstiegsseite `index.html` und in der Tabelle in `README.md`.
- Eigenes Repo bleibt weiterhin möglich (Hybrid): Pages im Repo aktivieren, in der Einstiegsseite mit Symbol
  `#i-repo` und Link `/<reponame>/` eintragen.
- Eigene Repos auf der Einstiegsseite: musiwo-website1 (Eleventy-Site, bleibt bewusst eigenes Repo wegen Build-Schritt
  und Grösse). Weitere eigene Repos mit Pages, bewusst **nicht** auf der Einstiegsseite: OevAbfahrtsanzeige2,
  OevAbfahrtsanzeige3 (Stand 2026-12-05).
- Bestehendes Repo als Unterordner übernehmen (so gemacht bei IoTools und OevAbfahrtsanzeige1):
  1. Altes Repo lokal klonen/aktualisieren, dann hier `git subtree add --prefix=<ordner> ../<repo> main`
     (übernimmt die Historie). Ordnername = alter Reponame, wenn die Adresse gleich bleiben soll.
  2. Einstiegsseite, `README.md` und diese Datei nachführen, pushen, testen.
  3. Altes Repo löscht der User auf GitHub (Settings → Danger Zone); solange es Pages hat, liefert GitHub
     unter derselben Adresse noch die alte Seite aus. Danach lokalen Ordner des alten Repos entfernen
     (vorher prüfen: keine offenen Änderungen, `HEAD` hier enthalten).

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
- Testen nach dem Push: Deployment dauert ca. 1–2 Minuten; per `curl` (mit `?x=<zufall>` gegen den Cache)
  prüfen, ob die neue Fassung ausgeliefert wird. Ein lokaler Test mit Headless-Browser wurde von der
  Rechteprüfung von Claude Code abgelehnt; das Aussehen im Browser prüft der User.
- Repos auf GitHub löschen oder umbenennen macht der User im Browser (kein `gh` mit `delete_repo` nötig).
- Das Repo ist **öffentlich**: keine persönlichen Daten, Secrets oder privaten Dateien unverschlüsselt committen.
- Kein `.nojekyll` anlegen: Jekyll sorgt dafür, dass Ordner mit Punkt (`.secrets/`) nicht ausgeliefert werden.

## Private Notizen (git-crypt)
- Alles, was nicht öffentlich sein muss (lokale Pfade, Testdateien, rechnerspezifische Details), steht in
  **`.secrets/NOTIZEN.md`**. Zu Beginn einer Session lesen, falls entsperrt; neue private Infos dort nachführen.
- `.secrets/` ist per git-crypt verschlüsselt im Repo (`.gitattributes`).
- git-crypt arbeitet mit einer Schlüsseldatei (Zufallsdaten). Diese liegt mit einem Passwort verschlüsselt (age)
  als `git-crypt-key.age` im Repo-Root; der User kennt nur dieses eine Passwort. Den Klartext-Schlüssel nie
  committen. Passwort wechseln (nur in einem entsperrten Klon): `git-crypt export-key <tmp>`, dann
  `age -p -o git-crypt-key.age <tmp>` in einem eigenen Fenster (User tippt das Passwort), `<tmp>` löschen.
- `git-crypt unlock` verlangt einen Klon ohne offene Änderungen (sonst «Working directory not clean»).
- `.cmd`-Dateien brauchen CRLF-Zeilenenden, sonst liest `cmd.exe` sie falsch (Fehler wie «Befehl "local"
  … nicht gefunden»). Mit Python bearbeiten und CRLF erhalten; `sed -i` hat hier CR entfernt.
- Entsperren geschieht automatisch: Ein Claude-Code-Hook beim Sessionstart (`.claude/settings.json` →
  `bin/secrets-check.sh`) prüft, ob der Klon entsperrt ist. Wenn nicht, öffnet er unter Windows ein eigenes
  Fenster mit `bin\secrets-unlock.cmd`, in dem der User die Passphrase eingibt. **Die Passphrase geht nie durch
  Claude** (nie danach fragen). Danach `.secrets/NOTIZEN.md` lesen. Fehlen `git-crypt` oder `age`, meldet der
  Hook das (Windows: `winget install AGWA.git-crypt` und `winget install FiloSottile.age`). Ohne Windows oder
  ohne Claude: `bin/secrets-unlock.sh` bzw. `bin\secrets-unlock.cmd` von Hand im eigenen Terminal.
- Vor jedem Commit unter `.secrets/`: `git-crypt status` prüfen, alles dort muss `encrypted` sein.
  Verschlüsselte Dateien lassen sich nicht mergen (bei Konflikt eine Seite wählen).
- Ist `.secrets/NOTIZEN.md` nicht lesbar (Datensalat), ist der Klon nicht entsperrt: den User fragen.

## Verworfene Ideen
- Download-Seite für OneDrive/SharePoint-Freigaben (2026-12-05): Eine Pages-Seite kann einen SharePoint-Ordner
  nicht per JavaScript auflisten (Graph-API verlangt Anmeldung, kein CORS). Machbar wäre nur eine von Hand
  gepflegte Linkliste (evtl. mit `download=1`, ungetestet). Vorerst nicht weiterverfolgt.
