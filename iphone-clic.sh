#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# iphone-clic.sh - connect and disconnect an iPhone with one click.
#
#   first click    mounts the iPhone on ~/iphone and opens the folder
#   second click   unmounts it: the cable can then be removed
#   A mount left hanging (cable pulled out) is cleaned up automatically.
#
# Usage:  iphone-clic.sh               connect / disconnect
#         iphone-clic.sh --install     add the icon to the applications menu
#         iphone-clic.sh --uninstall   remove the icon and the installed copy
#
# It never deletes files. Needs: ifuse, libimobiledevice (idevice_id,
# idevicepair), usbmuxd and fusermount. notify-send is optional.

FOLDER="$HOME/iphone"
MOUNTS="${IPHONE_CLIC_MOUNTS:-/proc/self/mounts}"   # changed only by the tests
DEST="$HOME/.local/bin/iphone-clic.sh"
LAUNCHER="$HOME/.local/share/applications/iphone-clic.desktop"

LINGUA="${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}"
t() { case "$LINGUA" in it*) echo "$2" ;; *) echo "$1" ;; esac; }   # english, italian

case "${1:-}" in
  "") ;;
  --install|--installa)
    mkdir -p "$(dirname "$DEST")" "$(dirname "$LAUNCHER")" || exit 1
    [ "$(readlink -f "$0")" = "$(readlink -f "$DEST")" ] || cp "$0" "$DEST" || exit 1
    chmod +x "$DEST"
    cat > "$LAUNCHER" <<EOF
[Desktop Entry]
Type=Application
Name=iPhone
Comment=Connect or disconnect the iPhone
Comment[it]=Collega o stacca l'iPhone
Exec=bash "$DEST"
Icon=phone
Terminal=false
Categories=Utility;
EOF
    t "Done: look for \"iPhone\" in the applications menu." \
      "Fatto: cerca \"iPhone\" nel menu delle applicazioni."
    exit 0 ;;
  --uninstall|--rimuovi)
    rm -f "$LAUNCHER" "$DEST"
    t "Removed." "Rimosso."
    exit 0 ;;
  *)
    t "Usage: iphone-clic.sh [--install | --uninstall]" \
      "Uso: iphone-clic.sh [--installa | --rimuovi]"
    exit 1 ;;
esac

say() {
  local m; m="$(t "$1" "$2")"
  echo "$m"
  command -v notify-send >/dev/null && notify-send -a iPhone "iPhone" "$m" 2>/dev/null
  return 0
}
mounted() { awk -v d="$FOLDER" '$2==d {f=1} END {exit !f}' "$MOUNTS"; }
alive()   { timeout 5 ls "$FOLDER/DCIM" >/dev/null 2>&1; }
unmount() { fusermount3 "$1" "$FOLDER" 2>/dev/null || fusermount "$1" "$FOLDER" 2>/dev/null; }
present() { [ -n "$(idevice_id -l 2>/dev/null)" ]; }

# one click at a time
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/iphone-clic-$(id -u).lock"
flock -n 9 || { say "Already working, please wait." "Sto già lavorando, aspetta un momento."; exit 0; }

for c in ifuse idevice_id idevicepair; do
  command -v "$c" >/dev/null || { say "Missing program: $c" "Manca il programma $c."; exit 1; }
done

if mounted; then
  if alive; then
    if unmount -u; then
      say "Disconnected. You can remove the cable." "Staccato. Ora puoi togliere il cavo."; exit 0
    fi
    say "Cannot disconnect: close open windows and photos, then try again." \
        "Non riesco a staccarlo: chiudi le finestre e le foto aperte, poi riprova."; exit 1
  fi
  # stale mount: remove it and go on
  unmount -uz; sleep 1
  mounted && { say "The old connection cannot be removed: restart the computer." \
                   "Il vecchio collegamento non si toglie: riavvia il PC."; exit 1; }
fi

mkdir -p "$FOLDER" || { say "Cannot use the folder $FOLDER." "Non riesco a usare la cartella $FOLDER."; exit 1; }
if [ -n "$(ls -A "$FOLDER")" ]; then
  say "The folder $FOLDER already contains files: move them and try again." \
      "La cartella $FOLDER contiene già dei file: spostali e riprova."; exit 1
fi

# wait for the phone, 30 seconds at most
if ! present; then
  say "Plug in the cable and unlock the iPhone." "Collega il cavo e sblocca l'iPhone."
  for _ in $(seq 30); do sleep 1; present && break; done
  present || { say "No iPhone found. Check the cable and try again." \
                   "Non vedo l'iPhone. Controlla il cavo e riprova."; exit 1; }
fi

# trust request, about 60 seconds at most
if ! idevicepair validate >/dev/null 2>&1; then
  say "Unlock the iPhone and tap Trust." "Sblocca l'iPhone e tocca Autorizza."
  OK=0
  for _ in $(seq 30); do idevicepair pair >/dev/null 2>&1 && { OK=1; break; }; sleep 2; done
  [ "$OK" = 1 ] || { say "The iPhone did not give its permission. Try again." \
                         "L'iPhone non ha dato l'autorizzazione. Riprova."; exit 1; }
fi

if ifuse "$FOLDER" 9>&-; then
  say "Connected. Click the iPhone icon again to disconnect." \
      "Collegato. Per staccarlo, clicca di nuovo sull'icona iPhone."
  xdg-open "$FOLDER" >/dev/null 2>&1 9>&- &
else
  say "Connection failed. Keep the iPhone unlocked and try again." \
      "Collegamento non riuscito. Tieni l'iPhone sbloccato e riprova."; exit 1
fi
