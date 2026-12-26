"""Public regional reads. Require valid HTTP ranges and complete BGZF blocks."""

import os, io, re, time, urllib.request, struct, hashlib, zipfile, gzip, zlib, sys
from pathlib import Path

C = Path("cache/genetics")
C.mkdir(exist_ok=True)


def region(url, a, b):
    # inclusive bounds. Fail closed if server does not support byte ranges.
    for i in range(5):
        try:
            q = urllib.request.Request(
                url,
                headers={
                    "Range": f"bytes={a}-{b}",
                    "Accept-Encoding": "identity",
                    "User-Agent": "PH-reanalysis/1.0",
                },
            )
            with urllib.request.urlopen(q, timeout=60) as r:
                if r.status != 206:
                    raise RuntimeError(f"not a range: {r.status} {url}")
                start, stop, total = map(
                    int,
                    re.match(
                        r"bytes (\d+)-(\d+)/(\d+)", r.headers["Content-Range"]
                    ).groups(),
                )
                assert start == a and stop == min(b, total - 1)
                data = r.read()
                assert len(data) == stop - start + 1
                return data, total
        except Exception as e:
            if i >= 4:
                raise
            time.sleep(2**i)


def record(path, url, comment):
    row = (
        "\t".join(
            [
                path.name,
                str(path.stat().st_size),
                hashlib.file_digest(path.open("rb"), "sha256").hexdigest(),
                url,
                comment,
            ]
        )
        + "\n"
    )
    f = Path("results/regional.tsv")
    if not f.exists() or row not in f.read_text():
        with f.open("a") as h:
            h.write(row)


def blocks(buf):
    marker = b"\x1f\x8b\x08\x04\x00\x00\x00\x00\x00\xff\x06\x00BC\x02\x00"
    j = buf.find(marker)
    if j < 0:
        raise ValueError("BGZF block absent")
    while j + 18 <= len(buf):
        assert buf[j : j + 16] == marker
        n = 1 + int.from_bytes(buf[j + 16 : j + 18], "little")
        if j + n > len(buf):
            break
        yield gzip.decompress(buf[j : j + n])
        j += n


def coords(line):
    fields = line.split(b"\t")
    return (int(fields[2]), int(fields[3]))


def bbj(t):
    path = C / f"BBJ_{t}.tsv"
    url = f"https://humandbs.dbcls.jp/files/hum0197/hum0197.v3.BBJ.{t}.v1.zip"
    if path.exists():
        return path
    head, total = region(url, 0, 131071)
    hdr = next(blocks(head)).splitlines()[0]
    z = zipfile.ZipFile(io.BytesIO(region(url, total - 4096, total - 1)[0]))
    info = z.infolist()[0]
    assert info.compress_type == zipfile.ZIP_STORED and ".auto." in info.filename
    left, right = 0, info.file_size - 150000
    while right - left > 130000:
        mid = (left + right) // 2
        rows = b"".join(blocks(region(url, mid, mid + 131071)[0])).splitlines()
        k = coords(rows[1])
        if k < (12, 51800000):
            left = mid
        else:
            right = mid
    high = right + 1500000
    data = b"".join(blocks(region(url, max(0, left - 131072), high)[0])).splitlines()[
        1:-1
    ]
    assert coords(data[0]) < (12, 51800000) and coords(data[-1]) > (12, 53100000)
    lines = [x for x in data if (12, 51800000) <= coords(x) <= (12, 53100000)]
    assert all(coords(x) <= coords(y) for x, y in zip(lines, lines[1:]))
    path.write_bytes(b"\n".join([hdr] + lines) + b"\n")
    record(
        path,
        url,
        "autosomes build 37 12:51800000-53100000 inclusive; verified BGZF CRC",
    )
    return path


if __name__ == "__main__":
    for t in ["Ht", "Hb"]:
        print(bbj(t), flush=True)
