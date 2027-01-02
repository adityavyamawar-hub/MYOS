"""Restore one LZ4 file without overwriting any existing destination."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile


def restore(source, destination, *, sparse=False):
    if not source.is_file():
        raise ValueError("Select an existing .lz4 file")
    if os.path.lexists(destination):
        raise FileExistsError(f"Already exists: {destination}")
    # Stage beside the destination. Only publish after a successful decode
    # and data sync. Linking is atomic and cannot replace an existing name.
    with tempfile.NamedTemporaryFile(dir=destination.parent, prefix=".drift-") as output:
        command = ["/usr/bin/myos-lz4", "-d", "-c"]
        if sparse:
            command.append("--sparse")
        subprocess.run(
            [*command, str(source.absolute())],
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


def plan_batch(sources, folder):
    """Check the entire list before publishing the first output."""
    if not folder.is_dir():
        raise NotADirectoryError(f"Choose an existing directory: {folder}")
    jobs = {}
    for source in sources:
        name = source.name.removesuffix(".lz4")
        if name == source.name or name in ("", ".", "..") or not source.is_file():
            raise ValueError(f"Expected an existing NAME.lz4 file: {source}")
        destination = folder / name
        if destination in jobs or os.path.lexists(destination):
            raise FileExistsError(f"Destination already in use: {destination}")
        jobs[destination] = source
    return [(source, dest) for dest, source in jobs.items()]


def main():
    parser = argparse.ArgumentParser(
        description="Restore SOURCE DESTINATION or --into DIR FILE.lz4 ...",
    )
    parser.add_argument("--sparse", action="store_true",
                        help="leave holes for zero ranges in disk images")
    parser.add_argument("--into", type=Path, metavar="DIR",
                        help="restore files into an existing folder, dropping .lz4")
    parser.add_argument("paths", type=Path, nargs="+", metavar="PATH")
    args = parser.parse_args()
    if args.into is None and len(args.paths) != 2:
        parser.error("provide SOURCE DESTINATION or --into DIR FILE.lz4 ...")
    try:
        jobs = (plan_batch(args.paths, args.into) if args.into is not None
                else [args.paths])
        for source, destination in jobs:
            restore(source, destination, sparse=args.sparse)
            print(f"Restored {destination}", flush=True)
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"Restore error: {error}\n")


if __name__ == "__main__":
    main()
