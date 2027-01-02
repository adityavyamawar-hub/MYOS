MyOS Drift 0.18   |   LZ4 and recovery

From the live desktop, open a terminal. To start an isolated shell, enter

    bash /run/archiso/bootmnt/myos/lz4/start

Use lz4 normally in that shell. Type exit to leave. Keep the USB connected.
Programs started in this shell inherit its command search path. Programs
that call /usr/bin/lz4 directly and programs that link liblz4 are unchanged.

Run this quick compatibility check separately

    bash /run/archiso/bootmnt/myos/lz4/start --check

The shell selects the existing MyOS v3 command on compatible CPUs and falls
back to the stock program elsewhere. It does not install packages, modify
system configuration or change the recovery and installation paths. The
compatibility check uses temporary files and does not measure speed.

Recovery and endurance checks
-----------------------------

Restore a single LZ4 file to a new path on a Linux filesystem such as
ext4 or Btrfs. Type the correct paths for your backup and destination.

    cd /run/archiso/bootmnt/myos/lz4
    python -B restore.py /path/backup.tar.lz4 /path/recovered.tar

This writes a file, without unpacking its contents. The destination must
be absent and its directory must support hard links. The temporary file
needs space for the full result. The LZ4 decoder checks any checksums in
the frame. Compare the result with your own trusted digest when available.
A directory sync error after publication means the file may already exist.

Check the active desktop and round-trip the kernel module tree once

    python -B soak.py

Run 97 desktop checks with 96 LZ4 and Zstandard load cycles over 24 hours

    python -B soak.py --day

Run as your desktop user. Keep the live USB attached, stay signed in and
keep the machine awake. Logs live under XDG_RUNTIME_DIR for this session.
Copy the printed log to a persistent location before ending the live session.
This check changes the command search path for its own processes only.

Batch restore
-------------
With the updated restore.py, choose an existing output directory on
a Linux volume that supports hard links. Run as your normal user.

    python -B restore.py --into /path/to/new-folder -- /path/to/backups/*.lz4

Each input loses its last .lz4 suffix. The command rejects duplicate
output names and existing paths before starting. A decoder or disk error
stops the batch. Previously completed files remain. Check free space and
verify trusted digests before using the results. Never run a restore
from an untrusted source with administrator privileges.

Optional sparse files
---------------------
On a filesystem supporting holes, use --sparse to avoid allocating
space for long runs of zeros. This can help with virtual disk backups.

    python -B restore.py --sparse disk.img.lz4 new.img
    python -B restore.py --sparse --into /path/to/new-folder -- *.img.lz4

The restored file keeps its logical size. Use du to see allocated space.
Future writes into holes may require more free space. Keep the ordinary
mode where you require upfront allocation. This restores regular files
only. Never use device paths or live VM disks as destinations.
