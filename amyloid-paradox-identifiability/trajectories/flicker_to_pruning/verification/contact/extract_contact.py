"""Re-create the normalized CSVs from the exact published sources (optional)."""
import hashlib
import io
import subprocess
import zipfile

import numpy as np
import openpyxl
import pymupdf

from analyze_contact import BASE, OBS, SIM, write_table

CACHE = BASE / "sources"
# PMC Open Access S3 objects, version and byte-level digest pinned.
SOURCES = {
    "liu": ("8182072", "gr5.jpg",
            "6b89fed19ba3f5bb0d32f05b2fe98e1819519c7d54504a92793c7b30902f2f0c"),
    "tremblay": ("2970556", "pbio.1000527.g003.jpg",
                 "f07306f2191929c1213df2235a7f907b44742fcbcf84a1bb922a2655fd87d2b5"),
    "fate": ("7470825", "elife-58435-fig2-data1.xlsx",
             "a019566480a90b29e3e4ee67abda147d73b4c580ab40a764d8a214fde1d66255"),
    "plx": ("7470825", "elife-58435-fig3-data3.xlsx",
            "c4ac5bd9ca37dbbdfc649f5a6c876c3f6b6f652d0984575433e2233f93ac9554"),
    "ca": ("9586953", "41467_2022_34035_MOESM4_ESM.zip",
           "502f267e77082ac190064a67cfd1806c6cc69bc90b0ca61340873be7c32730a0"),
    "timeline": ("5964317", "PMC5964317.1.pdf",
                 "0cf33e1e9d32efd2a88526c3edba7708b0c49111637ef94f55a731aacc5935be"),
}


def source(key):
    pmc, name, digest = SOURCES[key]
    CACHE.mkdir(parents=True, exist_ok=True)
    file = CACHE / name
    if not file.exists():
        url = f"https://pmc-oa-opendata.s3.amazonaws.com/PMC{pmc}.1/{name}"
        payload = subprocess.check_output(["curl", "-q", "-fsSL", "--retry", "3", url])
        if hashlib.sha256(payload).hexdigest() != digest:
            raise ValueError(f"{name} source changed")
        file.write_bytes(payload)
    if hashlib.sha256(file.read_bytes()).hexdigest() != digest:
        raise ValueError(f"{name} checksum mismatch")
    return file


def rows(sheet, n_col, start=2):
    return [r for r in sheet.iter_rows(min_row=start, max_col=n_col, values_only=True)
            if r[0] is not None]


def read_book(path):
    return openpyxl.load_workbook(path, read_only=True, data_only=True)


def injury():
    book = read_book(source("fate"))
    distance, contact, minutes = (rows(s, 6) for s in book.worksheets[:3])
    cells = []
    for a, b, c in zip(distance, contact, minutes, strict=True):
        assert a[:5] == b[:5] == c[:5]
        idx, lesion, fate, mouse, reps = a[:5]
        cells.append(dict(evidence=OBS, source_id=idx, injury=lesion, mouse=mouse,
                          fate=fate.replace("trasient", "transient"), replicates=reps,
                          distance_um=a[5], contacted_pct=b[5], duration_min=c[5]))
    book.close()
    write_table("data/injury_contacts.csv", cells)
    book = read_book(source("plx"))
    output = []
    for a, b in zip(rows(book.worksheets[1], 7), rows(book.worksheets[2], 8), strict=True):
        assert a[:6] == b[:6]
        idx, lesion, arm, visit, mouse, reps = b[:6]
        output.append(dict(evidence=OBS, source_id=idx, injury=lesion, mouse=mouse,
                           arm=arm, visit=visit, replicates=reps, gain_pct=b[6],
                           loss_pct=b[7], turnover_pct=a[6]))
    book.close()
    write_table("data/depletion.csv", output)


def calcium():
    with zipfile.ZipFile(source("ca")) as archive:
        for name, sheet, fields, count in [
            ("duration", "2b", ("duration_s", "frequency_hz"), 68),
            ("scrambled", "2c", ("duration_s", "frequency_hz"), 68),
            ("paired", "7b", ("off_hz", "on_hz"), 68),
            ("state", "7c", ("wake_off_hz", "wake_on_hz", "sleep_off_hz", "sleep_on_hz"), 58),
        ]:
            book = read_book(io.BytesIO(archive.read(f"Excel_Fig{sheet[0]}.xlsx")))
            values = list(book[sheet].iter_rows(min_row=5, max_col=len(fields), values_only=True))
            data = [dict(evidence=SIM if sheet == "2c" else OBS, source_row=i, **dict(zip(fields, r)))
                    for i, r in enumerate(values, 5) if any(v is not None for v in r)]
            book.close()
            assert len(data) == count and all(None not in row.values() for row in data)
            write_table("data/calcium_" + name + ".csv", data)


def spans(mask):
    edges = np.diff(np.r_[0, mask, 0])
    return list(zip(np.where(edges == 1)[0], np.where(edges == -1)[0], strict=True))


def minute(x):
    # Native underlying bitmap, 0 and 180 minute ticks at x=5 and 1897.
    return round(float(x - 5) * 180 / 1892, 3)


def timeline():
    with pymupdf.open(str(source("timeline"))) as doc:
        page = doc[7]
        rect = page.get_image_rects(310)[0]
        pix = pymupdf.Pixmap(doc, 310)
        pic = np.frombuffer(pix.samples, dtype=np.uint8).reshape(720, 1898, 3).astype(int)
        bars = spans((pic[:, 10:1800, 1] < 195).mean(1) > .55)
        centers = np.array([.5 * (i + j) for i, j in bars if j - i >= 5])
        assert len(centers) == 31
        table = []
        episodes = []
        for n, y in enumerate(centers, 1):
            line = pic[int(y)]
            end = 120 if line[1519, 1] > 200 else 180
            table.append(dict(evidence=OBS, plot_row=n, bar_end_min=end,
                              gain_marker_min="", loss_marker_min=""))
            for k, (a, b) in enumerate(spans((line[:, 0] - line[:, 1]) > 120), 1):
                episodes.append(dict(evidence=OBS, plot_row=n, segment=k,
                                     start_min=minute(a), end_min=minute(b)))
        # Gray arrows and black vertical ticks are vector paths over the raster.
        for drawing in page.get_drawings():
            box = drawing["rect"]
            if (40 <= box.y0 <= 260 and box.width <= 20 and box.height > 1
                    and (box.width < 3 or box.width > 7)):
                x = ((box.x0 + box.x1) / 2 - rect.x0) / rect.width * 1898
                y = ((box.y0 + box.y1) / 2 - rect.y0) / rect.height * 720
                idx = int(np.argmin(abs(centers - y)))
                assert abs(centers[idx] - y) < 11
                key = "loss_marker_min" if box.width < 3 else "gain_marker_min"
                assert table[idx][key] == ""
                table[idx][key] = minute(x)
    write_table("data/spines.csv", table)
    write_table("data/contacts.csv", episodes)


def next_day():
    # Manual readings on the original images. Fig. 5E lacks inter-group IDs.
    source("liu")
    points = []
    for group, marks in [
        ("touch", [(615, 311), (615, 317), (615, 337), (610, 369), (620, 369)]),
        ("no_touch", [(652, 433), (642, 438), (642, 454), (652, 454), (642, 460)]),
    ]:
        for x, y in marks:
            points.append(dict(evidence=OBS, group=group, center_x=x, center_y=y,
                               elimination_pct=round((466 - y) * 50 / (466 - 272), 4)))
    write_table("data/liu_5e.csv", points)
    # Fig. 3G, selected spines by location and arrow color, same panel only.
    source("tremblay")
    pairs = [("upper_left", "red", "red"), ("upper_right", "red", "red"),
             ("lower_left", "white", "orange"), ("lower_middle", "white", "red"),
             ("lower_right", "white", "red")]
    write_table("data/tremblay_3g.csv",
                [dict(evidence=OBS, location=loc, day0_arrow=a, day2_arrow=b,
                      apparent_contact=int(a == "white"), absent_day2=int(b == "orange"))
                 for loc, a, b in pairs])


if __name__ == "__main__":
    next_day()
    timeline()
    injury()
    calcium()
