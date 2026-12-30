"""Idempotent logger tracking every taste & design decision with alternatives considered."""

from __future__ import annotations

import json
from typing import List

from src.common import RESULTS

LOG_PATH = RESULTS / "design_decisions_log.json"


def record_decision(
    problem: str,
    topic: str,
    choice: str,
    alternatives: List[str],
    rationale: str,
) -> None:
    RESULTS.mkdir(parents=True, exist_ok=True)
    items = json.loads(LOG_PATH.read_text()) if LOG_PATH.exists() else []
    entry = {
        "problem": problem,
        "topic": topic,
        "choice": choice,
        "alternatives_considered": alternatives,
        "rationale": rationale,
    }
    for i, old in enumerate(items):
        if old["problem"] == problem and old["topic"] == topic:
            items[i] = entry
            break
    else:
        items.append(entry)
    LOG_PATH.write_text(json.dumps(items, indent=2))
