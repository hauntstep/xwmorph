#!/bin/bash
while true; do
  case "$(playerctl status 2>/dev/null)" in
    Playing|Paused)
      eww active-windows | grep -q '^musicpill:' || eww open musicpill ;;
    *)
      eww close musicpill music 2>/dev/null ;;
  esac
  sleep 2
done
