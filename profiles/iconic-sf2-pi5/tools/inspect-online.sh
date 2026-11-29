#!/usr/bin/env bash
# Read-only inspection of the Iconic cabinet's online (6-digit code) system.
#
# Runs from a computer on the same network as the cabinet. Nothing is written to
# the cabinet: every remote command only reads. Output lands locally in
# backups/inspect-<date>/ (git-ignored).
#
#   tools/inspect-online.sh survey            # one-time look at OS, front end, emulators, network
#   tools/inspect-online.sh capture [secs]    # run WHILE hosting/joining an online match (default 120s)
#
# Needs host.env (copy host.env.example) with CAB_HOST and CAB_USER, and SSH access.
# Lines that look like passwords, tokens or keys are redacted before they leave the cabinet.

set -euo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
[ -f "$HERE/host.env" ] || { echo "Missing $HERE/host.env (copy host.env.example)"; exit 1; }
# shellcheck disable=SC1091
source "$HERE/host.env"

MODE="${1:-survey}"
SECS="${2:-120}"
OUT="$HERE/backups/inspect-$(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$OUT"
SSH=(ssh -o ConnectTimeout=10 ${CAB_SSH_KEY:+-i "$CAB_SSH_KEY" -o IdentitiesOnly=yes} "$CAB_USER@$CAB_HOST")

# Shared remote helpers. The cabinet may only have busybox sh, so keep it POSIX.
REMOTE_LIB=$(cat <<'LIB'
redact() { awk '{ l = tolower($0); if (l ~ /(pass(word)?|token|secret|api.?key|auth|cookie|session)[^=:]*[=:]/) sub(/[=:].*/, "=<redacted>"); print }'; }
have()   { command -v "$1" >/dev/null 2>&1; }
hdr()    { printf "\n===== %s =====\n" "$1"; }
fe_dirs() { for d in "$HOME/xt/squashfs-root/usr/lib" /tmp/.mount_capcom*/usr/lib "$HOME/.local/share/DeadSignalLabs" "$HOME/.local/share/launcher"; do [ -d "$d" ] && echo "$d"; done; find / -xdev -type d -iname "*iconic*" 2>/dev/null | head -10; }
conns()  { if have ss; then ss -tunap 2>/dev/null; elif have netstat; then netstat -tunap 2>/dev/null; else cat /proc/net/tcp /proc/net/udp; fi; }
LIB
)

survey() {
"${SSH[@]}" "sh -s" <<EOF | tee "$OUT/survey.txt"
$REMOTE_LIB
hdr "system"
uname -a; cat /etc/os-release 2>/dev/null; cat /usr/share/batocera/batocera.version 2>/dev/null
uptime; df -h 2>/dev/null | head -20; free -m 2>/dev/null
hdr "tools available"
for t in ss netstat tcpdump strings file python3 curl getprop; do printf "%-8s %s\n" "\$t" "\$(command -v \$t || echo -)"; done

hdr "running processes"
ps -eo pid,user,args 2>/dev/null || ps

hdr "Iconic front end (capcom-launcher / Arcadia20XX)"
ls -la \$HOME/capcom-launcher.AppImage 2>/dev/null
pgrep -af "capcom-launcher|/launcher/launcher|arcadia/arcadia" | cut -c1-200
echo "front-end dirs:"; fe_dirs
for d in \$(fe_dirs); do find "\$d" -maxdepth 3 \( -iname "*online*" -o -iname "*netplay*" -o -iname "*lobby*" -o -name "*.rbk" -o -name "*_libretro.so" \) 2>/dev/null; done | sort -u | head -80
hdr "online.rbk files (type, size, differences from stock)"
for f in \$(for d in \$(fe_dirs); do find "\$d" -maxdepth 4 -name "online.rbk*" 2>/dev/null; done | sort -u); do
  printf "%s  %s bytes  %s\n" "\$f" "\$(wc -c < "\$f")" "\$(file -b "\$f" 2>/dev/null | cut -c1-60)"
done
for f in \$(for d in \$(fe_dirs); do find "\$d" -maxdepth 4 -name online.rbk 2>/dev/null; done); do
  [ -f "\$f.stock" ] && { cmp -s "\$f" "\$f.stock" && echo "\$f same as stock" || echo "\$f DIFFERS from stock"; }
  have strings && strings -n 5 "\$f" | head -40 | redact
done
hdr "launcher log (online lines)"
grep -i -E "online|netplay|lobby|room|code|spectat|relay|connect|peer|rollback" /var/log/capcom-launcher.log 2>/dev/null | tail -60 | redact

hdr "RetroArch / emulators"
for b in retroarch mame fbneo fbalpha ggpo; do command -v \$b; done
find / -xdev \( -iname "retroarch*" -o -iname "*_libretro.so" -o -iname "*ggpo*" -o -iname "*fbneo*" \) 2>/dev/null | grep -v -E "^/(proc|sys)" | head -100

hdr "netplay settings in retroarch.cfg files"
find / -xdev -name "retroarch*.cfg" 2>/dev/null | while read -r f; do
  echo "--- \$f"; grep -E "^(netplay|network_|mitm|discovery)" "\$f" 2>/dev/null | redact
done

hdr "config files in the front end"
for d in \$(fe_dirs); do
  find "\$d" -maxdepth 4 -type f \( -name "*.json" -o -name "*.cfg" -o -name "*.ini" -o -name "*.conf" -o -name "*.xml" -o -name "*.yaml" -o -name "*.yml" -o -name "*.toml" \) 2>/dev/null
done | head -100 | while read -r f; do
  echo "--- \$f"; grep -i -E "net|online|lobby|room|code|host|server|port|relay|spectat|url|http" "\$f" 2>/dev/null | head -40 | redact
done

hdr "online-related strings in front-end binaries"
if have strings; then
  for d in \$(fe_dirs); do
    find "\$d" -maxdepth 3 -type f -size +50k 2>/dev/null | head -30
  done | while read -r f; do
    echo "--- \$f (\$(file -b "\$f" 2>/dev/null | cut -c1-60))"
    strings -n 6 "\$f" 2>/dev/null | grep -i -E "netplay|lobby|room|spectat|relay|mitm|ggpo|rollback|matchmak|join code|host code|https?://|wss?://" | sort -u | head -60 | redact
  done
else
  echo "strings not installed"
fi

hdr "recent logs mentioning online play"
find / -xdev \( -name "*.log" -o -path "*/logs/*" \) -type f 2>/dev/null | grep -v -E "^/(proc|sys)" | head -50 | while read -r f; do
  m=\$(grep -i -E "netplay|lobby|room|spectat|relay|code|connect" "\$f" 2>/dev/null | tail -20)
  [ -n "\$m" ] && { echo "--- \$f"; echo "\$m" | redact; }
done

hdr "network"
ip addr 2>/dev/null || ifconfig; cat /etc/resolv.conf 2>/dev/null; cat /etc/hosts 2>/dev/null
hdr "listening / open connections (idle)"
conns
EOF
}

capture() {
  echo "Capturing for ${SECS}s. Now host (or join) an online match on the cabinet with the 6-digit code."
  "${SSH[@]}" "sh -s" <<EOF > "$OUT/capture.txt" 2>&1 &
$REMOTE_LIB
end=\$(( \$(date +%s) + $SECS ))
if have tcpdump && [ "\$(id -u)" = 0 ]; then
  # Headers only (-q, no payload): which hosts and ports the cabinet talks to.
  timeout $SECS tcpdump -nn -q -t -l -i any not port 22 2>/dev/null > /tmp/.iconic-cap.\$\$ &
fi
while [ \$(date +%s) -lt \$end ]; do
  hdr "\$(date +%T) connections"; conns | grep -v ":22 "
  # The launcher drives Iconic's lobby API with short-lived curl calls and starts
  # arcadia with the peer address, so log their command lines every second.
  for i in 1 2; do
    pgrep -af "curl|arcadia/arcadia" | grep -v pgrep | sed "s/^/\$(date +%T) proc /"
    sleep 1
  done
done
wait
if [ -f /tmp/.iconic-cap.\$\$ ]; then
  hdr "packet summary: peer, protocol, count"
  awk '{print \$2, \$3, \$4, \$5}' /tmp/.iconic-cap.\$\$ | sort | uniq -c | sort -rn | head -60
  rm -f /tmp/.iconic-cap.\$\$
fi
hdr "processes after the match"
ps -eo pid,user,args 2>/dev/null || ps
EOF
  wait
  echo "Saved $OUT/capture.txt"
}

case "$MODE" in
  survey)  survey;  echo "Saved $OUT/survey.txt" ;;
  capture) capture ;;
  *) echo "usage: $0 survey | capture [secs]"; exit 2 ;;
esac
