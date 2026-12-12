#!/data/data/com.termux/files/usr/bin/bash
# lan-host.sh  -  serve the NZP touch page to every device on your Wi-Fi / phone hotspot
# usage:  bash lan-host.sh [port]        (default port 8080)
cd "$(dirname "$0")" || exit 1
PORT="${1:-8080}"

ips=$( (ifconfig 2>/dev/null || ip -4 addr 2>/dev/null) \
  | grep -oE 'inet (addr:)?([0-9]{1,3}\.){3}[0-9]{1,3}' \
  | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | grep -v '^127\.')

echo "=================================================="
echo " Other phones on the same Wi-Fi / hotspot open:"
if [ -n "$ips" ]; then
  for ip in $ips; do echo "     http://$ip:$PORT"; done
else
  echo "     (IP not detected. Run: pkg install net-tools   then try again,"
  echo "      or read the IP from Android Wi-Fi / hotspot settings.)"
  echo "     http://<this-phone-IP>:$PORT"
fi
echo " This phone:  http://localhost:$PORT"
echo " Stop with Ctrl+C"
echo "=================================================="
exec python -m http.server "$PORT" --bind 0.0.0.0
