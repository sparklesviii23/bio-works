"""Optional extraction from versioned PMC supplements. Writes only below this file."""
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from io import BytesIO
from pathlib import Path
import argparse
import csv
import subprocess
from xml.etree import ElementTree as ET
from zipfile import ZipFile

import numpy as np
from PIL import Image, ImageSequence
from scipy.ndimage import gaussian_filter, maximum_filter

from ps_images import ROOT, use_mask, write
from PIL.TiffImagePlugin import ImageFileDirectory_v2

CACHE = ROOT / ".work" / "trial"
BASE = "https://pmc-oa-opendata.s3.amazonaws.com/"
ORIG = "PMC10548173.1"
CORR = "PMC11377753.1"
PREFIX = "EMBJ-42-e113246-s"
# Approximate visual targets, zero-based x,y. Match to raw maxima within two pixels.
ARROWS = np.array([(187,85), (361,97), (168,133), (280,141), (15,273)])


def digest(file):
    d = sha256()
    with file.open("rb") as f:
        for chunk in iter(lambda: f.read(1024**2), b""):
            d.update(chunk)
    return d.hexdigest()


def get(obj):
    file = CACHE / obj.split("/")[-1]
    if not file.exists():
        CACHE.mkdir(parents=True, exist_ok=True)
        tmp = file.with_suffix(".part")
        subprocess.run(["curl","-q","-fLsS","--retry","3", BASE + obj, "-o", str(tmp)], check=True)
        tmp.replace(file)
    return file


def files():
    for paper in (ORIG, CORR):
        xml = ET.parse(get(f"{paper}/{paper}.xml"))
        if paper == ORIG:
            yield ORIG + "/" + PREFIX + "002.pdf", "Peer review and author responses"
        for elem in xml.findall(".//supplementary-material"):
            media = elem.find("media")
            if media is not None:
                obj = media.get("{http://www.w3.org/1999/xlink}href")
                label = "".join(elem.itertext()).split("Click here")[0].strip()
                yield paper + "/" + obj, label


def luts(ifd):
    metadata = ifd.get(50839, b"")
    pos = 0
    values = []
    for size in ifd.get(50838, ()):
        if size == 768:
            values.append(metadata[pos + 255:pos + 768:256].hex())
        pos += size
    return values


def describe(arc, item):
    name = item.filename
    suffix = Path(name).suffix.lower()
    out = dict(archive=Path(arc.filename).name, member=name, nbytes=item.file_size,
               crc32=f"{item.CRC:08x}", width="", height="", mode="", imagej_images="",
               imagej_channels="", imagej_slices="", imagej_frames="", lut_rgb_hex="",
               movie_frames="", fps="", sheets="")
    if suffix in (".tif", ".jpg"):
        # ImageJ stacks have metadata in the first IFD. Avoid inflating a 755 MB stack.
        with arc.open(item) as src:
            buf = BytesIO(src.read(16 * 1024**2))
        if suffix == ".tif":
            ifd = ImageFileDirectory_v2(buf.read(8))
            buf.seek(ifd.next)
            ifd.load(buf)
            out.update(width=ifd[256], height=ifd[257], mode="bits " + str(ifd[258]))
            tags = dict(line.split("=", 1) for line in ifd.get(270, "").splitlines() if "=" in line)
            for k in ("images","channels","slices","frames"):
                out["imagej_" + k] = tags.get(k, "")
            out["lut_rgb_hex"] = " ".join(luts(ifd))
        else:
            im = Image.open(buf)
            out.update(width=im.width, height=im.height, mode=im.mode)
    if suffix == ".xlsx":
        with ZipFile(BytesIO(arc.read(item))) as wb:
            xml = ET.fromstring(wb.read("xl/workbook.xml"))
            out["sheets"] = " | ".join(s.get("name") for s in xml.findall(".//{*}sheet"))
    if suffix == ".avi":
        # AVI main header fields per AVIMAINHEADER, little-endian uint32.
        with arc.open(item) as src:
            header = src.read(4096)
        start = header.index(b"avih") + 8
        values = np.frombuffer(header, dtype="<u4", count=10, offset=start)
        out.update(width=values[8], height=values[9], movie_frames=values[4],
                   fps=round(1e6 / int(values[0]), 3), mode="MJPG" if b"MJPG" in header else "")
    return out


def inventory():
    records = list(files())
    with ThreadPoolExecutor(3) as pool:
        paths = list(pool.map(get, (key for key, _ in records)))
    sources, entries = [], []
    for (key, label), path in zip(records, paths):
        count = ""
        if path.suffix == ".zip":
            with ZipFile(path) as arc:
                items = [r for r in arc.infolist() if not r.is_dir() and not r.filename.startswith("__MACOSX/")]
                count = len(items)
                entries.extend(describe(arc, item) for item in items)
        sources.append(dict(title=label, url=BASE + key, bytes=path.stat().st_size,
                            sha256=digest(path), members=count))
    return sources, entries


def load_source(idx):
    name = PREFIX + f"{idx:03d}.zip"
    with (ROOT / "data/supplements.csv").open(newline="", encoding="utf-8") as file:
        expected = next(row["sha256"] for row in csv.DictReader(file) if row["url"].endswith(name))
    local = get(ORIG + "/" + name)
    if digest(local) != expected:
        raise ValueError(f"{name} checksum changed")
    return ZipFile(local)


def two_planes(blob):
    im = Image.open(BytesIO(blob))
    order = luts(im.tag_v2)
    assert sorted(order) == ["00ff00","ff00ff"] and im.n_frames == 2
    planes = np.array([np.array(f) for f in ImageSequence.Iterator(im)])
    return planes[order.index("ff00ff")], planes[order.index("00ff00")]


def jpeg_frames(avi):
    # For this particular MJPEG file, JPEG SOI and EOI markers delimit all packets.
    end = 0
    while (start := avi.find(b"\xff\xd8", end)) >= 0:
        end = avi.index(b"\xff\xd9", start) + 2
        yield np.array(Image.open(BytesIO(avi[start:end])))


def candidates(gfp, mask):
    sm = gaussian_filter(gfp.astype(float), 1)
    centers = []
    yy, xx = np.indices((17,17)) - 8
    rr = xx**2 + yy**2
    for y, x in np.argwhere((maximum_filter(sm, 11) == sm) & (sm >= 180)):
        if not (8 <= x < 504 and 40 <= y < 470):
            continue
        sl = np.s_[y-8:y+9, x-8:x+9]
        if not np.all(mask[sl][rr <= 9]):
            continue
        patch = gfp[sl]
        if patch[rr <= 9].mean() - np.median(patch[(rr > 25) & (rr <= 64)]) >= 40:
            centers.append((x, y))
    return np.array(centers)


def extract():
    with load_source(12) as arc:
        structure = {}
        for label, src in (("challenge","oABeta"), ("control","control")):
            names = sorted(n for n in arc.namelist() if "/1F/" + src in n)
            assert len(names) == 4
            structure[label] = np.array([two_planes(arc.read(n)) for n in names])
    with load_source(1) as arc:
        ps, gfp = two_planes(arc.read("Figure 2/2D/Figure 2_Raw.tif"))
        for name in ("Co-Culture", "Co-Culture+AnnV", "Neuron-only"):
            assert Image.open(BytesIO(arc.read("Figure 2/2I/" + name + ".tif"))).n_frames == 2
    with load_source(7) as arc:
        movie = arc.read("Movie EV5.avi")
    first = next(jpeg_frames(movie))
    assert first.shape == (512,512,3)
    centers = candidates(gfp, use_mask(first))
    d2 = ((ARROWS[:,None,:] - centers[None,:,:])**2).sum(axis=2)
    assert np.all((d2 <= 4).sum(axis=1) == 1)
    marked = d2.argmin(axis=1)
    # Exact sums over integer disks, by radius, time, center and RGB.
    rr, cc = np.indices((9,9)) - 4
    indices = []
    counts = []
    for radius in (2,3,4):
        hit = rr**2 + cc**2 <= radius**2
        counts.append(hit.sum())
        indices.append((centers[:,1,None] + rr[hit], centers[:,0,None] + cc[hit]))
    sums = np.empty((3,601,len(centers),3), dtype=np.uint16)
    for k, image in enumerate(jpeg_frames(movie)):
        for idx, disk in enumerate(indices):
            sums[idx,k] = image[disk].sum(axis=1)
    assert k == 600
    np.savez_compressed(ROOT / "data/images.npz", **structure, ps=ps, gfp=gfp, first=first,
                        last=image, centers=centers, marked=marked, sums=sums, counts=counts)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--inventory", action="store_true", help="Refresh metadata for 19 supplements")
    args = parser.parse_args()
    if args.inventory:
        a, b = inventory()
        write("data/supplements.csv", a)
        write("data/members.csv", b)
    extract()
