"""Draw the hill market's worn, plain-weave awning cloth. Run from the project root."""

from pathlib import Path

from PIL import Image

from ground_tiles import cloud, lattice

SIZE = 128
DYES = {"madder": (174, 66, 44), "woad": (57, 101, 113), "linen": (224, 193, 139)}


def cloth(base):
    image = Image.new("RGB", (SIZE, SIZE))
    for y in range(SIZE):
        for x in range(SIZE):
            # Alternating threads, with sun bleaching in larger patches.
            light = 0.84 + 0.30 * cloud(x / SIZE, y / SIZE, 5, 4, 17)
            thread = (9 if (x + y) % 2 else -9) + 10 * (lattice(x, y, 4) - 0.5)
            image.putpixel((x, y), tuple(round(c * light + thread) for c in base))
    return image


if __name__ == "__main__":
    for name, colour in DYES.items():
        cloth(colour).save(Path("assets/art/world/tiles") / f"cloth_{name}.png")
