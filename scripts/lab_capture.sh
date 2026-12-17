#!/usr/bin/env bash
# Isolated two-host lab: build it, generate traffic, capture, remove it.
set -euo pipefail

OUT="captures/task5.pcap"
TMP="$(mktemp -d)"
chmod 755 "$TMP"

cleanup() {
  for ns in t5client t5server; do
    ip netns pids "$ns" 2>/dev/null | xargs -r kill 2>/dev/null || true
    ip netns del "$ns" 2>/dev/null || true
  done
  rm -rf "$TMP"
}
trap cleanup EXIT

ip netns add t5client
ip netns add t5server
ip link add veth-c netns t5client type veth peer name veth-s netns t5server

# IPv6 off, to avoid extra background traffic
for ns in t5client t5server; do
  ip netns exec "$ns" sysctl -qw net.ipv6.conf.all.disable_ipv6=1 net.ipv6.conf.default.disable_ipv6=1 2>/dev/null || true
done

ip -n t5client link set veth-c address 02:00:00:00:00:01
ip -n t5server link set veth-s address 02:00:00:00:00:02
ip -n t5client addr add 192.0.2.10/24 dev veth-c
ip -n t5server addr add 192.0.2.20/24 dev veth-s
ip -n t5client link set veth-c up
ip -n t5server link set veth-s up

echo "<h1>Task 5 lab page</h1>" > "$TMP/index.html"
ip netns exec t5server python3 -m http.server 80 --bind 192.0.2.20 --directory "$TMP" >/dev/null 2>&1 &
ip netns exec t5server dnsmasq --keep-in-foreground --conf-file=/dev/null --no-resolv --no-hosts \
  --listen-address=192.0.2.20 --bind-interfaces --address=/lab.test/192.0.2.20 >/dev/null 2>&1 &
sleep 2

ip netns exec t5client tcpdump -i veth-c -U -w - 2>/dev/null > "$OUT" &
CAP=$!
sleep 2

ip netns exec t5client ping -c 4 192.0.2.20
ip netns exec t5client dig @192.0.2.20 lab.test +short +nocookie
ip netns exec t5client curl -s -A "lab-client" http://lab.test/ --resolve lab.test:80:192.0.2.20
sleep 2
kill -INT "$CAP"; wait "$CAP" || true

[ -n "${SUDO_USER:-}" ] && chown -R "$SUDO_USER": captures
echo "Saved $OUT"
