MyOS Drift 0.18   |   LZ4 live tools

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
