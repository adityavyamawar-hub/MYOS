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

## Optional compiler cache

Use the included drift-cc with ccache installed in a development VM.
For a project that normally uses GCC and honors CC and CXX, add the
directory of these scripts to PATH in your current terminal. From this
directory, run the first line, then change into your project.

```sh
export PATH="$PWD:$PATH"
# In a trusted project directory with a parallel-safe Makefile
drift-make CC="drift-cc gcc" CXX="drift-cc g++"
```

Keep the compiler your project already uses. Build normally to skip
these helpers. Set DRIFT_CACHE=0 to bypass caching in a script. The
wrapper also bypasses caching for explicit profile, coverage and response
file options, or when ccache is unavailable. Keep multi-stage profile
builds outside the wrapper. This does not accelerate a build where Make
already knows every output is current.

The default cache is private to your user under
`$XDG_CACHE_HOME/myos-ccache` or `$HOME/.cache/myos-ccache`. ccache
uses a 128 MB cleanup target. This is not a hard disk quota. Existing
CCACHE_DIR and CCACHE_MAXSIZE settings take precedence. The wrapper uses
the compiler's contents for its compiler check. Use a separate trusted cache
per toolchain and reset it when changing assemblers or external compiler
components. Keep ccache's normal correctness checks enabled. Never share
a writable cache between unrelated users or untrusted builds.

For this release the change is an opt-in development tool. No aliases,
shell startup edits, system library replacements or global flags are needed.

See the [cache and zlib measurements](CACHE-TRIAL.md) for trial results and limitations.
