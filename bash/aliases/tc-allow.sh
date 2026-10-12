# tc-allow <ip> [comment] — allowlist <ip>:22 for raw ssh through the session
# proxy container (RAW_ALLOWED_TARGETS in ~/driver/proxy-container/addon.py),
# then recreate the proxy so it is live. Host shell only.
function tc-allow() {
  local ip=${1:?usage: tc-allow <ip> [comment]} comment=${2:-thinclient}
  local addon=/home/christian/driver/proxy-container/addon.py
  # Append as the last entry of the RAW_ALLOWED_TARGETS set, before its closing brace.
  sed -i "/^RAW_ALLOWED_TARGETS = frozenset(/,/^    }/{/^    }/i\\
        (\"$ip\", 22),  # $comment
}" "$addon" && grep -n "\"$ip\"" "$addon" && /home/christian/driver/bin/proxy-container-up
}
