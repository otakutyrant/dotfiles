"""Pass the launcher credential to Bubblewrap over an anonymous file descriptor."""

import os
import sys


def main():
    """Replace this process with Bubblewrap, preserving the caller's stdin."""
    token = os.environ.pop("DOTFILES_SANDBOX_GH_TOKEN")
    options = b"--setenv\0GH_TOKEN\0" + os.fsencode(token) + b"\0"

    gemini_key = os.environ.pop("DOTFILES_SANDBOX_GEMINI_KEY", None)
    if gemini_key is not None:
        options += b"--setenv\0GEMINI_API_KEY\0" + os.fsencode(gemini_key) + b"\0"

    with os.fdopen(os.memfd_create("sandbox-bwrap-options"), "w+b") as args:
        args.write(options)
        args.seek(0)
        fd = args.fileno()
        os.set_inheritable(fd, True)
        os.execvp("bwrap", ["bwrap", "--clearenv", "--args", str(fd), *sys.argv[1:]])


if __name__ == "__main__":
    main()
