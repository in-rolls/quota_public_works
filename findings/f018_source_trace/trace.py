"""Trace UP seat locators back to the printed columns and archived CSVs."""

import csv
import io
import re
import subprocess
import xml.etree.ElementTree as ET
from collections import Counter, defaultdict
from pathlib import Path

UP = Path("../local_elections_up")
PIN = "15618681f8498482549af87a048b97e24b7d8f2b"
OUT = Path(__file__).parent / "results"
CACHE = Path("data/derived")
WOMAN = "³âùš¶âû"
BASE = {"ò®âû™ù½â«â", "ò®âåºâçù¥â«â§âûù«â", "ù¯â’æ•ã§âûù«â"}


def blob(path, ref=PIN):
    return subprocess.check_output(["git", "-C", UP, "show", f"{ref}:{path}"])


def rows(path, ref=PIN):
    return list(
        csv.DictReader(io.StringIO(blob(path, ref).decode("utf-8-sig")))
    )


def save(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    with tmp.open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=data[0], lineterminator="\n")
        writer.writeheader()
        writer.writerows(data)
    tmp.replace(path)


def number(value):
    return int(value) if re.fullmatch("[0-9]+", value) else None


def column(words, low, high):
    return "".join(t for x, _, t in sorted(words) if low <= x < high)


def printed(path, old=False):
    # Read the printed local number independently of row order. The right
    # edge keeps three-digit codes out of the adjacent serial column.
    pdf = blob(path)
    result = defaultdict(list)
    for start in range(1, 1410 if old else 2, 100):
        args = ["pdftotext", "-bbox", "-f", str(start)]
        if old:
            args.extend(["-l", str(start + 99)])
        html = subprocess.check_output(args + ["-", "-"], input=pdf)
        pages = ET.fromstring(html).findall(".//{*}page")
        for page, node in enumerate(pages, start):
            bands = defaultdict(list)
            starts = []
            for w in node.findall(".//{*}word"):
                x, right, y = (
                    float(w.get(k)) for k in ("xMin", "xMax", "yMin")
                )
                text = w.text or ""
                bands[round(y / 8)].append((x, right, text, y))
                if 54 < right < 63 and number(text) is not None:
                    starts.append((int(text), y))
            for serial, y in starts:
                band = round(y / 8)
                line = [
                    (x, right, text)
                    for j in range(band - 1, band + 2)
                    for x, right, text, h in bands[j]
                    if abs(h - y) < 4
                ]
                codes = [
                    t
                    for _, r, t in line
                    if (90 < r < 95 if old else 74 < r < 78)
                ]
                name = column(line, 113, 185) if old else column(line, 85, 159)
                seat = (
                    column(line, 185, 280) if old else column(line, 159, 259)
                )
                seat = re.sub("æ+", "æ", seat)
                flag = None
                if seat in BASE:
                    flag = 0
                elif seat == WOMAN or seat.removesuffix("-" + WOMAN) in BASE:
                    flag = 1
                if len(codes) == 1 and number(codes[0]) is not None and name:
                    result[page, serial].append((int(codes[0]), flag))
    return result


def audit_2010():
    earlier = rows("data/up_gp_sarpanch_2010.csv", "2f596a9")
    before = {r["order"]: r for r in earlier}
    files = defaultdict(list)
    for r in rows("data/raw/2010/up_gp_sarpanch_2010.csv"):
        files[r["original_filename"]].append(r)
    data = []
    for file, records in sorted(files.items()):
        index = printed("data/raw/2010/pradhan/" + file)
        by_page = defaultdict(list)
        for r in records:
            by_page[int(r["page"]) + 1].append(r)
        aligned = {}
        for page, group in by_page.items():
            numbers = sorted(n for j, n in index if j == page)
            ordered = sorted(group, key=lambda a: int(a["order"]))
            if len(numbers) == len(group):
                aligned.update(
                    {a["order"]: n for a, n in zip(ordered, numbers)}
                )
        rank = Counter()
        for r in sorted(records, key=lambda a: int(a["sr_no"])):
            page, serial = int(r["page"]) + 1, int(r["sr_no"])
            b = before[r["order"]]
            rank[r["block_code"]] += 1
            prior = b["gp_code"]
            same = all(
                b[k] == r[k] for k in ("original_filename", "page", "sr_no")
            )
            pos = rank[r["block_code"]]
            observed = aligned.get(r["order"])
            hits = index[page, observed]
            code, flag = hits[0] if len(hits) == 1 else (None, None)
            tokens = r["sr_gp_combo"].split()
            embedded_serial = number(tokens[0]) if tokens else None
            embedded = number(tokens[1]) if len(tokens) > 1 else None
            stored = number(r["gp_code"])
            evidence = {
                v
                for v in (number(prior) if same else None, embedded)
                if v is not None
            }
            status = "review"
            if code is not None and observed == embedded_serial:
                if stored == code and serial == observed:
                    status = "agrees"
                elif evidence == {code}:
                    status = "corroborated"
            data.append(
                dict(
                    file=file,
                    page=page,
                    serial=serial,
                    order=r["order"],
                    block=r["block_code"],
                    prior=prior if same else None,
                    stored=stored,
                    embedded=embedded,
                    position=pos,
                    embedded_serial=embedded_serial,
                    printed_serial=observed,
                    printed=code,
                    status=status,
                    source_serial=observed if status != "review" else None,
                    source_local=code if status != "review" else None,
                )
            )
    assert len(data) == 51861 == len(before)
    usable = [
        (r["file"], r["page"], r["source_serial"])
        for r in data
        if r["status"] != "review"
    ]
    assert len(set(usable)) == len(usable)
    assert all(
        r["source_local"] is None for r in data if r["status"] == "review"
    )
    save(CACHE / "up_2010_printed.csv", data)
    save(OUT / "codes_2010.csv", [r for r in data if r["status"] != "agrees"])
    print(Counter(r["status"] for r in data))


def audit_2005():
    early = list(
        csv.reader(
            io.StringIO(
                blob("data/up_gp_sarpanch_2005.csv", "4353c2a").decode(
                    "utf-8-sig"
                )
            )
        )
    )[1:]
    current = rows("data/raw/2005/up_gp_sarpanch_2005.csv")
    frequency = Counter((r["district_code"], r["sr_no"]) for r in current)
    early_ids = Counter(r[0] for r in early)
    first = {r[0]: r for r in early if early_ids[r[0]] == 1}
    raw = {r["order"]: r for r in current if r["order"] in first}
    with (CACHE / "trace_keys.csv").open() as f:
        targets = list(csv.DictReader(f))
    with (CACHE / "up_2010_printed.csv").open() as f:
        later = {r["order"]: r for r in csv.DictReader(f)}
    trace = []
    for t in targets:
        k = t["record"]
        if t["year"] == "2005":
            r = raw[k]
            assert (
                first[k][2:4]
                == [r["sr_no"], r["gp_code"]]
                == [t["serial"], t["local"]]
            )
            assert int(first[k][1]) + 1 == int(r["page"])
            reason = "in first CSV"
            if frequency[r["district_code"], r["sr_no"]] > 1:
                reason = "repeated serial in district"
        else:
            v = later[k]
            assert (v["stored"], v["serial"]) == (t["local"], t["serial"])
            assert (v["source_local"], v["source_serial"]) == (
                t["number"],
                t["printed"],
            )
            assert v["position"] == v["stored"]
            reason = "within-block position replaces printed number"
        trace.append({**t, "evidence": reason})
    save(OUT / "trace.csv", trace)

    # A gender token in the name column is only a warning. It cannot by
    # itself identify the reservation category or justify recoding a seat.
    index = printed("data/raw/2005/g_pradhan.pdf", old=True)
    flags = []
    for k, original in first.items():
        if k not in raw:
            continue
        r = raw[k]
        spill = original[6].strip().startswith("महिला") or r[
            "elected_sarpanch_name"
        ].strip().startswith("महिला")
        displaced = bool(re.match(r"^महिला\s*-\s*\S", r["sex"].strip()))
        if not (spill or displaced):
            continue
        page, serial = number(r["page"]), number(r["sr_no"])
        hits = index.get((page, serial), [])
        printed_flag = None
        if (
            len(hits) == 1
            and hits[0][0] == number(r["gp_code"])
            and frequency[r["district_code"], r["sr_no"]] == 1
        ):
            printed_flag = hits[0][1]
        flags.append(
            dict(
                record=k,
                page=page,
                serial=serial,
                displaced=displaced,
                original_split=original[6].strip().startswith("महिला"),
                later_split=r["elected_sarpanch_name"]
                .strip()
                .startswith("महिला"),
                stored_marker=int("महिला" in r["gp_reservation_status"]),
                printed_at_locator=printed_flag,
            )
        )
    assert {"27779", "34618"} <= {r["record"] for r in flags}
    save(OUT / "column_review.csv", flags)
    print(
        Counter((r["stored_marker"], r["printed_at_locator"]) for r in flags)
    )


if __name__ == "__main__":
    audit_2010()
    audit_2005()
