"""Published RV proteome tables, rehosted byte copies at a pinned revision with Git blob digest check."""

from geo import *

REPO = "https://raw.githubusercontent.com/yanqin-niu/PH-RV-remodeling/99a86bff9ed3779a2d780fc2a574a4c93dc293e6/data/raw/"


def book(i):
    name = f"44161_2022_113_MOESM{i}_ESM.xlsx"
    h = {
        3: "974af883c6e29b283dedc9b2433d4ef76524cee8",
        4: "2094897cf2825314344fc405fbaf3efbb07c59db",
    }[i]
    p = grab(REPO + name)
    assert (
        hashlib.sha1(f"blob {p.stat().st_size}\0".encode() + p.read_bytes()).hexdigest()
        == h
    )
    return p


if __name__ == "__main__":
    for i in [3, 4]:
        print(book(i), flush=True)
    print(geo(134890))
