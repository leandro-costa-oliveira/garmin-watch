"""Connect IQ selects one resource set for the target's screen family."""
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[1]
BASE = 416
DIAMETERS = (360, 390, BASE, 454, 466)


def resources(diameter):
    return PROJECT / f"resources-round-{diameter}x{diameter}"


def px(value, diameter):
    return (value * diameter + BASE // 2) // BASE
