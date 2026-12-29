"""Verify every frozen input before running. Never refresh the manifest on a normal rerun."""

from pathlib import Path
import hashlib

root = Path(__file__).resolve().parent


def digest():
    paths = [
        p
        for d in [
            "genetics/data",
            "energy/data",
            "dynamics/data",
            "bridge/data",
            "circuits/data",
            "pauses/data",
            "vascular/data",
        ]
        for p in (root / d).rglob("*")
        if p.is_file() and not p.name.startswith(".")
    ]
    paths += [root / name for name in ["genetics/PLAN.md", "genetics/PLAN.sha256"]]
    return "".join(
        f"{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.relative_to(root)}\n"
        for p in sorted(paths)
    )


def verify():
    if digest() != (root / "INPUTS.sha256").read_text():
        raise ValueError("Frozen data do not match INPUTS.sha256")


if __name__ == "__main__":
    verify()
