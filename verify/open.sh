#!/bin/bash
# Opens folders with the Tecolot just built, as another app does, and says what came up.
products="$RUNNER_TEMP/DerivedData/Build/Products/Debug"
app=$(ls -d "$products"/*.app | grep -i tecolot | head -1)
name=$(basename "$app" .app)
shots="$RUNNER_TEMP/shots"
mkdir -p "$shots"
echo "app: $app, macOS $(sw_vers -productVersion)"
plutil -extract CFBundleDocumentTypes json -o - "$app/Contents/Info.plist" || echo "no document types"

one="$HOME/probe one"
two="$HOME/probe two"
three="$HOME/probe three"
mkdir -p "$one" "$two" "$three"
echo hello > "$HOME/probe.txt"

swiftc -o "$RUNNER_TEMP/windows" verify/windows.swift
swiftc -o "$RUNNER_TEMP/handlers" verify/handlers.swift

descendants() {
  local child
  for child in $(pgrep -P "$1"); do
    echo "$child"
    descendants "$child"
  done
}

shot=0
say() {
  shot=$((shot + 1))
  echo
  echo "=== $1"
  local pid
  pid=$(pgrep -f "$app/Contents/MacOS/" | head -1)
  echo "pid: ${pid:-none}"
  echo "windows:"
  "$RUNNER_TEMP/windows" "$name"
  osascript -e "tell application \"System Events\" to get name of windows of process \"$name\"" 2>&1 | sed 's/^/  titles: /'
  echo "folders its programs are in:"
  if [ -n "$pid" ]; then
    for child in $(descendants "$pid"); do
      lsof -a -d cwd -p "$child" -Fcn 2>/dev/null | tr '\n' ' '
      echo
    done | sort | sed 's/^/  /'
  fi
  screencapture -x "$shots/$shot.png" 2>&1
}

quit() {
  osascript -e "tell application \"$name\" to quit" 2>&1 &
  local asked=$!
  sleep 5
  kill "$asked" 2>/dev/null
  if pgrep -f "$app/Contents/MacOS/" > /dev/null; then
    echo "didn't quit by itself: ended"
    pkill -f "$app/Contents/MacOS/"
    sleep 2
  fi
}

open -a "$app" "$one"
echo "open: $?"
sleep 12
say "1. started by a folder: probe one"

open -a "$app" "$two" "$three"
echo "open: $?"
sleep 6
say "2. already running, two more: probe two and three"

open -a "$app" "$HOME/probe.txt"
echo "open: $?"
sleep 4
say "3. given a file, which it can't open"

quit
open -a "$app" "$one"
echo "open: $?"
sleep 12
say "4. started by a folder with windows to restore: probe one on top"

quit
open -a "$app"
echo "open: $?"
sleep 10
say "5. started with nothing"

echo
echo "=== what macOS says opens a folder"
"$RUNNER_TEMP/handlers" "$one"
echo
echo "=== crashes"
ls "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null | grep -i tecolot || echo none
pkill -f "$app/Contents/MacOS/"
exit 0
