from geo import grab, geo, meta
import xml.etree.ElementTree as ET

base = "https://pmc-oa-opendata.s3.amazonaws.com/PMC13753616.2/"


def supp(n):
    return grab(base + f"44161_2026_885_MOESM{n}_ESM.xlsx")


if __name__ == "__main__":
    root = ET.parse(grab(base + "PMC13753616.2.xml"))
    for el in root.findall(".//supplementary-material"):
        print(
            el.get("id"),
            " ".join("".join(el.itertext()).split())[:110],
            [
                i.attrib.get("{http://www.w3.org/1999/xlink}href")
                for i in el.findall(".//media")
            ],
        )
