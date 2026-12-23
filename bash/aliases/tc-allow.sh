# tc-allow <ip> [comment] — allowlist <ip>:22 for raw ssh through the session
# proxy container (RAW_ALLOWED_TARGETS in ~/driver/proxy-container/addon.py),
# then recreate the proxy so it is live. Host shell only.
function tc-allow() {
  local ip=${1:?usage: tc-allow <ip> [comment]} comment=${2:-thinclient}
  local addon=/home/christian/driver/proxy-container/addon.py
  if grep -q "(\"$ip\", 22)" "$addon"; then
    echo "tc-allow: $ip:22 already allowlisted" >&2
    return 0
  fi
  # An empty set is one line (`... = frozenset()`): open it into a block first.
  sed -i 's/^\(RAW_ALLOWED_TARGETS\b.*= frozenset\)()$/\1(\n    {\n    }\n)/' "$addon"
  # Append as the last entry of the set, before its closing brace.
  sed -i "/^RAW_ALLOWED_TARGETS\b.*= frozenset($/,/^    }/{/^    }/i\\
        (\"$ip\", 22),  # $comment
}" "$addon"
  if ! grep -n "(\"$ip\", 22)" "$addon"; then
    echo "tc-allow: RAW_ALLOWED_TARGETS not found in $addon, nothing changed" >&2
    return 1
  fi
  /home/christian/driver/bin/proxy-container-up
}
