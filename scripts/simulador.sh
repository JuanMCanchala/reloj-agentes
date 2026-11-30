#!/usr/bin/env bash
# En un Mac con Xcode: genera el proyecto, compila para el simulador del reloj y saca las capturas de las dos pantallas
# (capturas/agents.png y capturas/detalle.png) en modo demo. Uso: scripts/simulador.sh [nombre del simulador]
set -euo pipefail
cd "$(dirname "$0")/.."
command -v xcodegen >/dev/null || brew install xcodegen
xcodegen generate --quiet

QUIERO=${1:-}
elegir() {
  xcrun simctl list devices available -j | python3 -c '
import json, sys
quiero = sys.argv[1]
devs = [d for rt, ds in json.load(sys.stdin)["devices"].items() if "watchOS" in rt for d in ds]
if quiero:
    devs = [d for d in devs if d["name"] == quiero] or devs
# el más grande de la serie normal (como el de la foto), si no el que haya
orden = sorted(devs, key=lambda d: ("Series" not in d["name"], "Ultra" in d["name"], d["name"]))
print(orden[0]["udid"] if orden else "")
' "$QUIERO"
}
runtime_watch() {
  xcrun simctl list runtimes available -j | python3 -c '
import json, sys
rts = [r for r in json.load(sys.stdin)["runtimes"] if r.get("platform") == "watchOS" or "watchOS" in r.get("name", "")]
print(rts[-1]["identifier"] if rts else "")
'
}
SIM=$(elegir)
if [ -z "$SIM" ]; then
  # Sin simulador del reloj: baja la plataforma si hace falta y crea uno.
  RT=$(runtime_watch)
  [ -n "$RT" ] || { xcodebuild -downloadPlatform watchOS; RT=$(runtime_watch); }
  TIPO=$(xcrun simctl list devicetypes -j | python3 -c '
import json, sys
ts = [t for t in json.load(sys.stdin)["devicetypes"] if "Watch" in t["name"] and "Series" in t["name"]]
print(ts[-1]["identifier"] if ts else "")
')
  [ -n "$RT" ] && [ -n "$TIPO" ] && xcrun simctl create "Reloj agentes" "$TIPO" "$RT" >/dev/null
  SIM=$(elegir)
fi
[ -n "$SIM" ] || { echo "No hay simuladores de watchOS: xcodebuild -downloadPlatform watchOS" >&2; exit 1; }
echo "simulador: $(xcrun simctl list devices | grep "$SIM" | sed 's/^ *//')"
xcrun simctl boot "$SIM" 2>/dev/null || true
xcrun simctl bootstatus "$SIM" -b >/dev/null

xcodebuild -project Agentes.xcodeproj -scheme Agentes -configuration Debug -destination "id=$SIM" \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO build -quiet
APP=build/Build/Products/Debug-watchsimulator/Agentes.app
BID=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Info.plist")
xcrun simctl install "$SIM" "$APP"
xcrun simctl status_bar "$SIM" override --time "2:21" 2>/dev/null || true

mkdir -p capturas
# un prefijo por tamaño de reloj: capturas/42mm-agents.png, capturas/46mm-detalle.png…
NOMBRE=$(xcrun simctl list devices -j | python3 -c 'import json,sys; print(next(d["name"] for ds in json.load(sys.stdin)["devices"].values() for d in ds if d["udid"]==sys.argv[1]))' "$SIM")
PRE=$(echo "$NOMBRE" | sed -n 's/.*(\([0-9]*mm\)).*/\1-/p')
xcrun simctl terminate "$SIM" "$BID" 2>/dev/null || true
xcrun simctl launch "$SIM" "$BID" >/dev/null
sleep 4
xcrun simctl io "$SIM" screenshot "capturas/${PRE}agents.png" >/dev/null
xcrun simctl terminate "$SIM" "$BID"
xcrun simctl launch "$SIM" "$BID" -detalle demo-cmm-server >/dev/null
sleep 4
xcrun simctl io "$SIM" screenshot "capturas/${PRE}detalle.png" >/dev/null
xcrun simctl shutdown "$SIM" 2>/dev/null || true
echo "listo: capturas/${PRE}agents.png capturas/${PRE}detalle.png"
