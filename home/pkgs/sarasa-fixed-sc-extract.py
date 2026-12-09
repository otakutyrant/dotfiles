"""Extract the Sarasa Fixed SC face from a Sarasa Gothic TTC collection."""

import sys

from fontTools.ttLib import TTCollection


def main() -> None:
    source, destination = sys.argv[1], sys.argv[2]
    family = "Sarasa Fixed SC"
    written = 0

    for font in TTCollection(source).fonts:
        if font["name"].getDebugName(1) != family:
            continue
        style = font["name"].getDebugName(2).replace(" ", "")
        font.save(f"{destination}/SarasaFixedSC-{style}.ttf")
        written += 1

    if written == 0:
        raise SystemExit(f"No {family} face found in {source}")


if __name__ == "__main__":
    main()
