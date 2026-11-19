#!/usr/bin/env bash
# Starts the virtual desktop for Session 2. Safe to run more than once.
#
#   Xtigervnc   a virtual screen (an X server) that is also a VNC server
#   fluxbox     a tiny window manager: title bars, focus, stacking
#   websockify  bridges VNC to the browser, serving the noVNC web client on port 6080
#
# That is all a "computer" is for our agent: a screen it can photograph and a mouse and keyboard
# it can drive (with xdotool).
export DISPLAY="${DISPLAY:-:1}"
GEOMETRY="${DESKTOP_GEOMETRY:-1280x800}"
WEB="$HOME/.novnc-web"
LOGS="${TMPDIR:-/tmp}/harbor_desktop"
mkdir -p "$LOGS"

if xdotool getdisplaygeometry >/dev/null 2>&1; then
  echo "desktop already running on $DISPLAY"
else
  rm -f "/tmp/.X${DISPLAY#:}-lock" "/tmp/.X11-unix/X${DISPLAY#:}"
  setsid nohup Xtigervnc "$DISPLAY" -geometry "$GEOMETRY" -depth 24 -dpi 96 -rfbport 5901 \
      -localhost=1 -SecurityTypes None -AlwaysShared -AcceptSetDesktopSize=0 >"$LOGS/xvnc.log" 2>&1 &
  for _ in $(seq 50); do xdotool getdisplaygeometry >/dev/null 2>&1 && break; sleep 0.2; done
  setsid nohup fluxbox >"$LOGS/fluxbox.log" 2>&1 &
  sleep 1
  xsetroot -solid "#24364a" 2>/dev/null || true
  echo "desktop started on $DISPLAY ($GEOMETRY)"
fi

if ! pgrep -f "websockify.*6080" >/dev/null; then
  rm -rf "$WEB"; mkdir -p "$WEB"
  cp -r /usr/share/novnc/. "$WEB/"
  cat >"$WEB/index.html" <<'HTML'
<!doctype html><meta charset="utf-8"><title>Harbor Desktop</title>
<meta http-equiv="refresh" content="0; url=vnc.html?autoconnect=true&resize=scale&reconnect=true">
HTML
  cat >"$WEB/watch.html" <<'HTML'
<!doctype html><meta charset="utf-8"><title>Harbor Desktop (watch)</title>
<meta http-equiv="refresh" content="0; url=vnc.html?autoconnect=true&resize=scale&reconnect=true&view_only=true">
HTML
  setsid nohup websockify --web "$WEB" 6080 localhost:5901 >"$LOGS/websockify.log" 2>&1 &
  echo "noVNC on port 6080"
fi
