#!/bin/bash
cache=/tmp/eww-art
mkdir -p "$cache"
title=$(playerctl metadata title 2>/dev/null)
artist=$(playerctl metadata artist 2>/dev/null)
status=$(playerctl status 2>/dev/null)
url=$(playerctl metadata mpris:artUrl 2>/dev/null)
len=$(playerctl metadata mpris:length 2>/dev/null)
art=""
case "$url" in
  file://*) art=${url#file://} ;;
  http*)
    f="$cache/$(echo "$url" | md5sum | cut -d' ' -f1)"
    [ -f "$f" ] || curl -sL "$url" -o "$f"
    art=$f ;;
esac
jq -nc --arg t "$title" --arg a "$artist" --arg s "${status:-Stopped}" --arg i "$art" --argjson l "${len:-0}" \
  '{title:$t,artist:$a,status:$s,art:$i,length:($l/1000000|floor)}'
