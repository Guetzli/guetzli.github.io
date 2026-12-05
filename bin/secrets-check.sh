#!/usr/bin/env bash
# Claude-Code-Hook beim Sessionstart (.claude/settings.json): prüft, ob .secrets/ entsperrt ist.
# Wenn nicht, öffnet er unter Windows ein eigenes Fenster mit bin\secrets-unlock.cmd, damit der User die
# Passphrase dort eingibt (sie geht nie durch Claude). Die Ausgabe hier landet als Kontext bei Claude.
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/..}" || exit 0

if [ -f "$(git rev-parse --git-dir 2>/dev/null)/git-crypt/keys/default" ]; then
  echo "Private Notizen sind entsperrt: .secrets/NOTIZEN.md jetzt lesen (siehe AGENTS.md)."
  exit 0
fi

missing=""
command -v git-crypt >/dev/null 2>&1 || missing="$missing git-crypt"
command -v age >/dev/null 2>&1 || missing="$missing age"
if [ -n "$missing" ]; then
  echo "Private Notizen (.secrets/) sind NICHT entsperrt, und es fehlt:$missing."
  echo "Dem User sagen: unter Windows 'winget install AGWA.git-crypt' bzw. 'winget install FiloSottile.age'"
  echo "(Linux: apt install git-crypt age), danach Claude Code neu starten; der Hook öffnet dann das Entsperr-Fenster."
  exit 0
fi

case "$(uname -s 2>/dev/null)" in
  MINGW*|MSYS*|CYGWIN*)
    dir=$(cygpath -w "$PWD")
    powershell.exe -NoProfile -Command "Start-Process cmd.exe -WorkingDirectory '$dir' -ArgumentList '/c', 'title Secrets entsperren (guetzli.github.io) & bin\secrets-unlock.cmd & pause'" >/dev/null 2>&1 \
      && opened=1
    ;;
esac

if [ -n "$opened" ]; then
  echo "Private Notizen (.secrets/) sind NICHT entsperrt. Es wurde ein eigenes Fenster «Secrets entsperren» geöffnet,"
  echo "in dem der User die Passphrase eingibt. Dem User das kurz sagen; die Passphrase nie selbst erfragen."
  echo "Sobald der User meldet, dass es geklappt hat, .secrets/NOTIZEN.md lesen."
else
  echo "Private Notizen (.secrets/) sind NICHT entsperrt. Dem User sagen: in einem eigenen Terminal"
  echo "bin/secrets-unlock.sh (bzw. bin\\secrets-unlock.cmd) ausführen. Die Passphrase nie selbst erfragen."
fi
exit 0
