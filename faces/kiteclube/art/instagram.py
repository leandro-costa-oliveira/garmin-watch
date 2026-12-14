"""Encode the public profile with a four-module quiet zone and integer modules."""
from pathlib import Path

import qrcode

PROFILE = "https://www.instagram.com/kiteclube/"


def generate(directory, max_size):
    qr = qrcode.QRCode(error_correction=qrcode.constants.ERROR_CORRECT_Q, border=4)
    qr.add_data(PROFILE)
    qr.make(fit=True)
    qr.box_size = max_size // (qr.modules_count + 2 * qr.border)
    qr.make_image().save(directory / "instagram.png")


if __name__ == "__main__":
    generate(Path(__file__).parent, 480)
