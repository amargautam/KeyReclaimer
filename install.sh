#!/bin/bash
set -e

BINARY_NAME="keyreclaimer"
BINARY_PATH="/usr/local/bin/$BINARY_NAME"
PLIST_NAME="com.amargautam.keyreclaimer.plist"
PLIST_PATH="$HOME/Library/LaunchAgents/$PLIST_NAME"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

case "${1:-install}" in
  install)
    echo "🔨 Compiling KeyReclaimer..."
    swiftc -O -o "$BINARY_NAME" "$SCRIPT_DIR/KeyReclaimer.swift"

    echo "📦 Installing binary to $BINARY_PATH..."
    sudo cp "$BINARY_NAME" "$BINARY_PATH"
    sudo chmod +x "$BINARY_PATH"
    rm "$BINARY_NAME"

    echo "⚙️  Installing launch agent..."
    mkdir -p "$HOME/Library/LaunchAgents"
    cp "$SCRIPT_DIR/$PLIST_NAME" "$PLIST_PATH"

    echo "🚀 Loading launch agent..."
    launchctl bootout "gui/$(id -u)/$PLIST_NAME" 2>/dev/null || true
    launchctl bootstrap "gui/$(id -u)" "$PLIST_PATH"

    echo ""
    echo "✅ KeyReclaimer installed and running!"
    echo ""
    echo "⚠️  IMPORTANT: You need to grant Accessibility permission."
    echo "   1. Open System Settings → Privacy & Security → Accessibility"
    echo "   2. Click '+' and add /usr/local/bin/keyreclaimer"
    echo "   3. Or if prompted, click 'Allow'"
    echo ""
    echo "   Check status:  cat /tmp/keyreclaimer.log"
    echo "   Uninstall:     $0 uninstall"
    ;;

  uninstall)
    echo "🛑 Stopping KeyReclaimer..."
    launchctl bootout "gui/$(id -u)/$PLIST_NAME" 2>/dev/null || true

    echo "🗑  Removing files..."
    sudo rm -f "$BINARY_PATH"
    rm -f "$PLIST_PATH"
    rm -f /tmp/keyreclaimer.log

    echo "✅ KeyReclaimer fully uninstalled."
    ;;

  status)
    if launchctl print "gui/$(id -u)/$PLIST_NAME" &>/dev/null; then
      echo "✅ KeyReclaimer is running"
      echo "📋 Recent log:"
      tail -5 /tmp/keyreclaimer.log 2>/dev/null || echo "   (no log yet)"
    else
      echo "❌ KeyReclaimer is not running"
    fi
    ;;

  *)
    echo "Usage: $0 {install|uninstall|status}"
    exit 1
    ;;
esac
