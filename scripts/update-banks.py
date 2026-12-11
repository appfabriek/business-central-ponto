#!/usr/bin/env python3
"""Regenerate BANKS.md from Ponto's public list of financial institutions.

Usage: python3 scripts/update-banks.py > BANKS.md
No credentials needed: GET https://api.myponto.com/financial-institutions is public.
"""
import datetime
import json
import urllib.request

COUNTRIES = {
    "AT": "Austria", "BE": "Belgium", "BG": "Bulgaria", "CZ": "Czech Republic", "DE": "Germany",
    "DK": "Denmark", "EE": "Estonia", "ES": "Spain", "FI": "Finland", "FR": "France", "HR": "Croatia",
    "HU": "Hungary", "IE": "Ireland", "IT": "Italy", "LT": "Lithuania", "LU": "Luxembourg", "LV": "Latvia",
    "NL": "Netherlands", "NO": "Norway", "PL": "Poland", "PT": "Portugal", "RO": "Romania", "SE": "Sweden",
    "SK": "Slovakia",
}


def fetch():
    url = "https://api.myponto.com/financial-institutions?page%5Blimit%5D=100"
    items = []
    while url:
        req = urllib.request.Request(url, headers={"Accept": "application/json"})
        with urllib.request.urlopen(req, timeout=30) as response:
            data = json.load(response)
        items += [x["attributes"] for x in data["data"] if not x["attributes"].get("deprecated")]
        url = data.get("links", {}).get("next")
    return items


def main():
    items = fetch()
    by_country = {}
    for a in items:
        by_country.setdefault(a.get("country") or "", []).append(a)
    order = sorted(by_country, key=lambda c: (c == "", COUNTRIES.get(c, c)))
    today = datetime.date.today().isoformat()

    print("# Banks supported through Ponto")
    print()
    print(f"All {len(items)} banks and payment providers that Ponto lists, in {len(order) - ('' in by_country)} "
          f"countries, so you can check whether your bank works with this Business Central extension.")
    print(f"Generated on {today} from Ponto's public API with `scripts/update-banks.py`.")
    print()
    print("Status comes from Ponto: **stable** works reliably, **beta** works but is still being tested, "
          "**experimental** may not work yet. The extension itself does not depend on the bank: if Ponto can "
          "read the account, Business Central gets the transactions.")
    print()
    print("| Country | Banks | Stable |")
    print("|---|---:|---:|")
    for c in order:
        rows = by_country[c]
        name = COUNTRIES.get(c, c) if c else "No country (payment providers)"
        anchor = name.lower().replace(" ", "-").replace("(", "").replace(")", "")
        stable = sum(1 for a in rows if a.get("status") == "stable")
        print(f"| [{name}](#{anchor}) | {len(rows)} | {stable} |")
    for c in order:
        rows = sorted(by_country[c], key=lambda a: (a.get("name") or "").lower())
        name = COUNTRIES.get(c, c) if c else "No country (payment providers)"
        print()
        print(f"## {name}")
        print()
        print("| Bank | BIC | Status |")
        print("|---|---|---|")
        for a in rows:
            bank = (a.get("name") or "").replace("|", "/")
            print(f"| {bank} | {a.get('bic') or ''} | {a.get('status') or ''} |")


if __name__ == "__main__":
    main()
