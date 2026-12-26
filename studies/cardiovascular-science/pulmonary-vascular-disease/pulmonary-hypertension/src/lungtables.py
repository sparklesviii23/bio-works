from geo import *
import xml.etree.ElementTree as ET


def sheets():
    base = "https://pmc-oa-opendata.s3.amazonaws.com/"
    url = base + "?list-type=2&prefix=PMC12391885."
    q = ET.fromstring(urllib.request.urlopen(url, timeout=30).read())
    keys = [x.text for x in q.findall(".//{*}Key") if x.text.endswith(".xlsx")]
    return [grab(base + k, "lung_" + k.split("/")[-1]) for k in keys]


if __name__ == "__main__":
    print([x.name for x in sheets()])
