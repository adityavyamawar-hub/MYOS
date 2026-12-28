// Run a private, optimized CLI only on CPUs with the complete v3 feature set.
#include <unistd.h>
#include <stdio.h>
int main(int argc, char **argv) {
    (void)argc;
    argv[0] = "lz4";
    if (__builtin_cpu_supports("x86-64-v3"))
        execv("/usr/lib/myos-drift/lz4-v3", argv);
    execv("/usr/bin/lz4", argv);
    perror("myos-lz4");
    return 127;
}
