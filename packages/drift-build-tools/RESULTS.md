# MyOS Drift build trial

The optional launcher ran two independent recipes on two virtual cores. The baseline was plain GNU Make with no inherited job settings. The change saves time on parallel-safe projects that would otherwise run serially. The measured benefit comes from parallel execution and is available on both systems. The launcher adds no new compiler optimizations to existing parallel builds.

## Results in seconds

Two warmup pairs and ten measured pairs per workload on each guest. Times show the median and the full measured range. Lower is better.

| Task | Guest | Plain make | Drift Make | Time saved |
| --- | --- | ---: | ---: | ---: |
| Compile nine C objects | MyOS | 1.439 (1.383–1.707) | 0.823 (0.795–0.855) | 42.8% |
| Compile nine C objects | CachyOS | 1.438 (1.396–1.567) | 0.826 (0.796–0.855) | 42.6% |
| Compress six files | MyOS | 1.799 (1.752–1.909) | 0.966 (0.938–1.008) | 46.3% |
| Compress six files | CachyOS | 1.776 (1.748–1.872) | 0.965 (0.957–0.978) | 45.7% |
| Repeated build and compression | MyOS | 3.197 (3.131–3.392) | 1.709 (1.662–1.774) | 46.5% |
| Repeated build and compression | CachyOS | 3.349 (3.239–3.467) | 1.762 (1.708–1.895) | 47.4% |

On the equally optimized fresh-boot comparisons, MyOS finished compilation 2.57 ms earlier and compression 1.23 ms later. The required differences were 46.85 and 37.39 ms respectively, twice the larger sample standard deviation. Neither comparison established an OS winner.

## Scope and stability

The diskless KVM guests used 2 vCPUs and 3072 MiB each. The MyOS side used the Cove ISO kernel and selected base files. The CachyOS side used its installed kernel and equivalent files. Both used identical shared GCC, GNU Make and gzip tools from CachyOS for the test only. No CachyOS packages or settings were added to MyOS. Both ran without desktop sessions or system services.

All output manifests matched. All separate gzip outputs and both final mixed sets round-tripped. Each continuous run alternated serial and parallel work within one boot. The continuous test ran once per guest in fixed guest order, so its results are supplemental.

- MyOS completed 24 mixed passes in 59.58 seconds including validation.
- CachyOS completed 24 mixed passes in 62.21 seconds including validation.

Both guests passed explicit job limit, inherited Make flags, nested Make, CPU quota, memory limit and failed recipe checks. The optional script was tested directly. The package recipe was not built or installed. This does not validate long-term stability, battery life, thermal behavior, an installed desktop, or a system-wide speed advantage. The existing ISO, compiler flags and kernel settings remain unchanged.
