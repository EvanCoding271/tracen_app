#!/usr/bin/env python3
"""Downloads the pictures used by the app from Figma.

The links are temporary: Figma expires them about 7 days after 12 Dec 2026.
Run this once, soon, and keep the downloaded files with the project.
"""
import pathlib
import shutil
import subprocess
import sys
import urllib.request

BASE = "https://www.figma.com/api/mcp/asset/"
IMAGES = {
    "login_hero": "790ff1ae-67bc-4370-9c6a-d4b1a1997612/f2562c61a970c34b.png",
    "hero_back": "e007014b-58d5-417a-bafb-7e7b936c93d1/dfc282a2137c602a.png",
    "hero_art": "e007014b-58d5-417a-bafb-7e7b936c93d1/b4f29b9e5fb50066.png",
    "card_astral": "e007014b-58d5-417a-bafb-7e7b936c93d1/1dd3508785b9bcac.png",
    "card_teyvat": "e007014b-58d5-417a-bafb-7e7b936c93d1/a66a3d12a0b632c9.png",
    "emblem": "e007014b-58d5-417a-bafb-7e7b936c93d1/56266efb179f68a0.png",
    "spica": "61e3b39f-3a0d-46f5-bb01-55626904503e/99f611fa3703aeb2.png",
    "teyvat_banner": "61e3b39f-3a0d-46f5-bb01-55626904503e/e51cf14115b25f70.png",
    "qr": "78c0abe5-2e44-4382-81d8-7e7803a6e274/110d53c618edb190.png",
    "collection": "7887bfea-b3bb-490b-b294-e3dd1929260d/98e5a30b6a748df7.png",
    "neko_soup": "7887bfea-b3bb-490b-b294-e3dd1929260d/c8cfa3b832badeed.png",
    "ice_cream": "c9fb7e65-4fac-4cdd-81a6-442dc001a37a/ac627a27aecf97e3.png",
    "upgrade_card_1": "3ce6491b-d37c-405d-a7bb-86e2ca6db29b/a90b6b9fa4c5a196.png",
    "upgrade_card_2": "3ce6491b-d37c-405d-a7bb-86e2ca6db29b/fd40b8eef16cfa59.png",
    "dream_cone": "84a77c87-3bfe-4646-a02b-c3d06a20e671/03625dd34658fa3f.png",
}


def download(url: str) -> bytes:
    """Tries Python first, then the system's curl.

    On Windows, Python can fail to verify certificates that curl (which uses the
    Windows certificate store) accepts. Verification stays on in both.
    """
    try:
        request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(request, timeout=60) as response:
            return response.read()
    except Exception:
        curl = shutil.which("curl")
        if not curl:
            raise
        result = subprocess.run([curl, "-fsSL", "--max-time", "90", url], capture_output=True)
        if result.returncode != 0:
            raise RuntimeError(result.stderr.decode(errors="replace").strip())
        return result.stdout


def main() -> int:
    out = pathlib.Path(__file__).resolve().parent.parent / "assets" / "images"
    out.mkdir(parents=True, exist_ok=True)
    failed = []
    for name, path in IMAGES.items():
        target = out / f"{name}.png"
        if target.exists() and target.stat().st_size > 0:
            continue
        try:
            data = download(BASE + path)
            if not data:
                raise ValueError("empty file")
            target.write_bytes(data)
            print("saved", target.name)
        except Exception as error:  # keep going so one bad link does not stop the rest
            failed.append(name)
            print("FAILED", name, error)
    if failed:
        print(f"\n{len(failed)} image(s) missing. Export them from Figma into {out}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
