"""Exercise the live restore CLI with the actual MyOS decoder and a private directory."""
from pathlib import Path
import subprocess
import sys
import tempfile


def check(script, folder):
    def cli(*args, ok=True):
        result = subprocess.run([sys.executable, "-B", str(script), *args],
                                capture_output=True, cwd=folder)
        assert result.returncode == (0 if ok else 1), result
        assert not list(folder.rglob(".drift-*")), "orphan temporary file"

    payload = bytes(range(256)) * 1025
    encoded = subprocess.check_output(["/usr/bin/myos-lz4", "-1", "-c"], input=payload)
    out = folder / "dest"
    out.mkdir()
    for name in ("a file", "-dash"):
        (folder / (name + ".lz4")).write_bytes(encoded)
    (folder / "broken.lz4").write_bytes(encoded[:-1])
    cli("a file.lz4", "original")
    assert (folder / "original").read_bytes() == payload
    cli("a file.lz4", "original", ok=False)
    cli("broken.lz4", "bad", ok=False)
    assert not (folder / "bad").exists()
    print("PASS legacy CLI, no overwrite and truncated input")

    (out / "-dash").symlink_to("absent")
    cli("--into", "dest", "--", "a file.lz4", "-dash.lz4", ok=False)
    assert (out / "-dash").is_symlink() and not (out / "a file").exists()
    (out / "-dash").unlink()
    for other in ("missing.lz4", "a file.lz4", "original"):
        cli("--into", "dest", "a file.lz4", other, ok=False)
        assert not list(out.iterdir())
    print("PASS dangling symlink, missing input, duplicate name and suffix checks")

    cli("--into", "dest", "--", "a file.lz4", "broken.lz4", "-dash.lz4", ok=False)
    assert [f.name for f in out.iterdir()] == ["a file"]
    assert (out / "a file").read_bytes() == payload
    print("PASS stops on corruption and keeps the completed file")
    (out / "a file").unlink()
    cli("--into", "dest", "--", "a file.lz4", "-dash.lz4")
    for name in ("a file", "-dash"):
        assert (out / name).read_bytes() == payload
    cli("--into", "dest", "a file.lz4", ok=False)
    assert (out / "a file").read_bytes() == payload
    print("PASS spaces, leading dash and existing batch destination")

    for n, data in enumerate((b"", bytes(4194305), b"a" + bytes(1048577) + b"b")):
        archive = folder / f"image{n}.lz4"
        archive.write_bytes(subprocess.check_output(
            ["/usr/bin/myos-lz4", "-1", "-c"], input=data))
        cli("--sparse", "--into", "dest", archive.name)
        assert (out / f"image{n}").read_bytes() == data
    cli("--sparse", "broken.lz4", "invalid", ok=False)
    assert not (folder / "invalid").exists()
    print("PASS sparse empty, trailing zeros, embedded zeros and corrupt archive")


if __name__ == "__main__":
    default = Path(__file__).resolve().parents[1] / "packages/myos-lz4/live/restore.py"
    target = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else default
    with tempfile.TemporaryDirectory(dir=Path.cwd()) as tmp:
        check(target, Path(tmp))
