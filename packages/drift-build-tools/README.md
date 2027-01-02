# Drift Make

Use this optional launcher in a development VM with GNU Make installed.
Choose a trusted project that supports parallel builds. Check its build
instructions first. Run as an ordinary user in that project's directory.

```sh
bash /path/to/drift-build-tools/drift-make
bash /path/to/drift-build-tools/drift-make -j1
```

The second command explicitly requests one job. You can go back to plain
`make` at any time. The launcher leaves the system configuration, compiler
flags, kernel, caches and desktop unchanged. It is separate from the ISO
and the default MyOS package set.

When no jobs or inherited Make options are specified, the launcher requests
two jobs if at least two processors and 2 GiB of available memory are visible.
It checks CPU and memory budgets on visible cgroup v2 slices. Low headroom
keeps GNU Make's ordinary behavior. The checks are a point-in-time estimate.
A large compiler process can use several GiB. For memory-heavy code, nested
tools with their own thread pools or projects with incomplete dependencies,
use a known-safe explicit job count. An explicit user setting takes precedence.
Use only in trusted source trees. Makefiles can execute arbitrary commands.

Projects already built with `make -j2` should expect similar performance
on two cores. This helps builds that previously left one core idle.
The result depends on independent work being available.

## Testing and packaging

Run `bash check ./drift-make` from this directory to check flag handling
and propagation of failed recipes. For an optional Arch package, use
`makepkg` as a regular user in a clean Arch build guest with base-devel.
Review the recipe and package before installation. The standalone script
does not need a package build.
