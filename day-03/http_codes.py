import re
from collections import Counter

pat = re.compile(r'^(\S+) .*"(\w+) (\S+) HTTP/1.1" (\d{3}) \d+ (\d+)ms$')

rows = [
    pat.match(line).groups()
    for line in open("../data/access.log")
    if pat.match(line)
]

codes = Counter(row[3] for row in rows)

print("Requests:", len(rows))

for code in sorted(codes):
    print(f"  {code}: {codes[code]}")

ok = sum(
    count for code, count in codes.items()
    if code.startswith(("2", "3"))
)

print(f"Success rate (2xx + 3xx): {ok / len(rows) * 100:.1f} %")

not_found = Counter(
    row[2] for row in rows if row[3] == "404"
).most_common(1)[0]

print(f"Most 404s: {not_found[0]} ({not_found[1]})")

print("Methods:", dict(Counter(row[1] for row in rows)))
