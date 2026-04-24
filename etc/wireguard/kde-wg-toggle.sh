#!/bin/bash


tempfile=$(mktemp)
conffile="/etc/wireguard/wg0.conf"
WAIT=2

START() {
  sudo wg-quick up wg0
  sleep $WAIT
}

STOP() {
  sudo wg-quick down wg0
  sleep $WAIT
}

WOT() {
while read -r line;do
  conf+=("$line")
done < <(sudo cat "$conffile")

while read -r line2;do
  wgshow+=("$line2")
done < <(sudo wg show wg0 2>&1)

{
  printf '%s\n' "${conf[@]}"
  printf '\n---\n\n'
  printf '%s\n' "${wgshow[@]}"
} > "$tempfile"
}

CHOICE=$(kdialog --menu "WireGuard Control" \
  start "Start VPN" \
  stop "Stop VPN" \
  status "Status")

case "$CHOICE" in
  start)
    START
    WOT
    kdialog --textbox "$tempfile" 600 400
    ;;
    
  stop)
    STOP
    WOT
    kdialog --textbox "$tempfile" 600 400
    ;;
    
  status)
    WOT
    kdialog --textbox "$tempfile" 600 400
    ;;
esac
rm "$tempfile"
