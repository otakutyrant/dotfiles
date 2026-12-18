"""Verify that Xcursor resolves the Home Manager default theme to the chosen cursor."""

import ctypes as c
import sys


class Image(c.Structure):
    _fields_ = [
        ("version", c.c_uint32),
        ("size", c.c_uint32),
        ("width", c.c_uint32),
        ("height", c.c_uint32),
        ("xhot", c.c_uint32),
        ("yhot", c.c_uint32),
        ("delay", c.c_uint32),
        ("pixels", c.POINTER(c.c_uint32)),
    ]


class Images(c.Structure):
    _fields_ = [
        ("nimage", c.c_int),
        ("images", c.POINTER(c.POINTER(Image))),
        ("name", c.c_char_p),
    ]


def load_cursor(library, theme, size):
    result = library.XcursorLibraryLoadImages(b"left_ptr", theme.encode(), size)
    assert result, f"Unable to load the {theme} cursor theme"
    try:
        frames = []
        for i in range(result.contents.nimage):
            image = result.contents.images[i].contents
            frames.append(
                (
                    image.width,
                    image.height,
                    image.xhot,
                    image.yhot,
                    image.delay,
                    c.string_at(image.pixels, image.width * image.height * 4),
                )
            )
        return frames
    finally:
        library.XcursorImagesDestroy(result)


def main():
    path, theme, size = sys.argv[1:]
    size = int(size)
    library = c.CDLL(path)
    library.XcursorLibraryLoadImages.argtypes = [c.c_char_p, c.c_char_p, c.c_int]
    library.XcursorLibraryLoadImages.restype = c.POINTER(Images)
    library.XcursorImagesDestroy.argtypes = [c.POINTER(Images)]
    library.XcursorImagesDestroy.restype = None

    selected = load_cursor(library, theme, size)
    default = load_cursor(library, "default", size)
    assert selected, "The selected cursor has no image frames"
    assert default == selected, "The default cursor differs from the selected theme"
    assert all(frame[:2] == (size, size) for frame in selected)


if __name__ == "__main__":
    main()
