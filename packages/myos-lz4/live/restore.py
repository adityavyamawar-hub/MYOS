"""Restore one LZ4 file without overwriting any existing destination."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile


def restore(source, destination):
    if not source.is_file():
        raise ValueError("Select an existing .lz4 file")
    if os.path.lexists(destination):
        raise FileExistsError(f"Already exists: {destination}")
    # Stage beside the destination. Only publish after a successful decode
    # and data sync. Linking is atomic and cannot replace an existing name.
    with tempfile.NamedTemporaryFile(dir=destination.parent, prefix=".drift-") as output:
        subprocess.run(
            ["/usr/bin/myos-lz4", "-d", "-c", str(source.absolute())],
            stdout=output, check=True,
        )
        output.flush()
        os.fsync(output.fileno())
        os.link(output.name, destination)
    directory = os.open(destination.parent, os.O_DIRECTORY | os.O_RDONLY)
    try:
        os.fsync(directory)
    except OSError as error:
        raise OSError(f"File created. Directory sync failed: {error}") from error
    finally:
        os.close(directory)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    try:
        restore(args.source, args.destination)
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"Restore error: {error}\n")
    print(f"Restored {args.destination}")


if __name__ == "__main__":
    main()
