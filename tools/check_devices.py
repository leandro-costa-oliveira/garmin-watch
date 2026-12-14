"""Reject unsupported targets and incomplete SDK installations before exporting."""
import sys
from pathlib import Path
from xml.etree import ElementTree as ET

manifest = ET.parse(sys.argv[1])
products = [node.attrib["id"] for node in manifest.findall(".//{*}product")]
if not products:
    sys.exit("Nenhum dispositivo no manifesto.")
if len(sys.argv) > 2:
    if sys.argv[2] not in products:
        sys.exit(f"Dispositivo ausente do manifesto: {sys.argv[2]}")
    products = [sys.argv[2]]

profiles = Path.home() / ".Garmin/ConnectIQ/Devices"
missing = [p for p in products if not (profiles / p / "compiler.json").is_file()]
if missing:
    sys.exit("Instale os perfis pelo SDK Manager (make manager): " + ", ".join(missing))
