
#!/usr/bin/env bash
# day-01/inventory.sh - run: bash day-01/inventory.sh
# Linux shell basics: list, count, search and pipe.
# Works in WSL, a Linux VM, Codespaces or Colab (!bash).

set -euo pipefail

echo "Lines in the access log: $(wc -l < data/access.log)"
echo "Requests that failed (5xx): $(grep -cE 'HTTP/[0-9.]+" 5[0-9]{2} ' data/access.log)"

echo "Top 3 visitor IPs:"
cut -d' ' -f1 data/access.log | sort | uniq -c | sort -rn | head -3

echo "Servers in servers.csv: $(tail -n +2 data/servers.csv | wc -l)"
echo "Prod servers: $(grep -c ',prod,' data/servers.csv)"

echo "Server with the fullest disk:"
tail -n +2 data/servers.csv | sort -t, -k5,5nr | head -1 | cut -d, -f1,5

echo "Server with the highest CPU usage:"
tail -n +2 data/servers.csv | sort -t, -k3,3nr | head -1 | cut -d, -f1,3
