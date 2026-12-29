"""Optional provenance audit for soluble amyloid, reusing verified clinical inputs."""

import hashlib
import subprocess

from model import HERE, SOL

URL = "https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/CTAD-2025/Horie-et-al_Effects-of-LEC-on-PF_CTAD25-final.pdf?hash=304348d8-7554-4f86-97fb-c184adfe48ae"
SHA = "7739fec272516d4ef932de715d71cb7f1117e0fd028b799abdee5234253cce7b"


def check():
    cache = HERE.parent / "private"
    cache.mkdir(exist_ok=True, mode=0o700)
    path = cache / "horie25.pdf"
    content = (
        path.read_bytes()
        if path.exists()
        else subprocess.check_output(["curl", "-fsSL", URL])
    )
    if hashlib.sha256(content).hexdigest() != SHA:
        raise ValueError("Check updated source and page number")
    if not path.exists():
        path.write_bytes(content)
    txt = subprocess.check_output(
        ["pdftotext", "-f", "8", "-l", "8", str(path), "-"], text=True
    )
    txt = " ".join(txt.split())
    for r in SOL:
        for s in [
            f"{int(r['treated_percent'])}%, placebo: {int(r['placebo_percent'])}%",
            f"p={r['p_value']:.4f}",
            f"at {int(r['month'])} month",
        ]:
            if s not in txt:
                raise ValueError("Recheck slide 8 values")
    print("Both total protofibril changes and p-values match CTAD 2025 slide 8.")


if __name__ == "__main__":
    check()
