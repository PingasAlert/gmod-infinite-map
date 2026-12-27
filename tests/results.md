# Windows LuaJIT and Sandbox results

The tested addon is [9bfa3f3](https://github.com/PingasAlert/gmod-infinite-map/tree/9bfa3f3a0a844f81307579253310cf6b1e0cf389). Its only gameplay code change since [bfa3f5e](https://github.com/PingasAlert/gmod-infinite-map/tree/bfa3f5e701491636f6215e5c7799629ebcd8f63c) is in `InfMap.unlocalize_vector`. It scales a fresh offset by the full chunk width and adds the position in place. This saves two temporary vectors per call with a supplied chunk. See the [InfMap2 review](infmap2.md) and [test instructions](README.md).

The December 26, 2026 runs used game build `261203`. Both the client and server reported Lua 5.1 with JIT enabled. The x86 game used LuaJIT 2.0.4 and x64 used LuaJIT 2.1.0-beta3. Standalone checks used matching LuaJIT releases built for Windows. These builds have different LuaJIT versions, so comparisons between architectures include more than CPU bitness.

## In-game performance

The four revisions are upstream (`8dac2c7`), the earlier fixes (`a1a00ed`), the preceding refactor with the gameplay fixes (`bfa3f5e`) and this fork (`9bfa3f3`). The change column compares this fork to the preceding refactor at the same prop count and architecture.

### x86

| Frozen props | Upstream FPS | Earlier fixes FPS | Previous FPS | Fork FPS | Change | Fork FPS range |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 729.41 | 730.62 | 731.48 | 724.61 | -0.94% | 716.08–730.32 |
| 132 | 246.34 | 250.75 | 268.51 | 270.88 | +0.88% | 270.26–285.57 |
| 500 | 84.84 | 82.60 | 92.99 | 94.55 | +1.67% | 92.65–94.82 |

| Frozen props | Mean ms | P95 ms | P99 ms | Previous mean ms | Previous P95 ms | Previous P99 ms |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 1.38 | 2.00 | 2.95 | 1.37 | 2.01 | 2.99 |
| 132 | 3.69 | 5.01 | 5.72 | 3.72 | 5.08 | 5.84 |
| 500 | 10.58 | 13.07 | 13.99 | 10.75 | 13.14 | 14.09 |

### x64

| Frozen props | Upstream FPS | Earlier fixes FPS | Previous FPS | Fork FPS | Change | Fork FPS range |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 820.58 | 801.59 | 791.59 | 798.55 | +0.88% | 779.21–842.59 |
| 132 | 265.83 | 239.32 | 278.09 | 276.29 | -0.65% | 276.13–291.32 |
| 500 | 86.69 | 84.19 | 91.47 | 94.55 | +3.37% | 94.03–94.81 |

| Frozen props | Mean ms | P95 ms | P99 ms | Previous mean ms | Previous P95 ms | Previous P99 ms |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 1.25 | 1.92 | 2.71 | 1.26 | 1.93 | 2.70 |
| 132 | 3.62 | 5.18 | 6.22 | 3.60 | 5.10 | 6.23 |
| 500 | 10.58 | 14.03 | 15.35 | 10.93 | 14.60 | 16.10 |

At 500 props, the fork recorded higher FPS than the previous revision in all six matched rounds. The median rose 1.67% on x86 and 3.37% on x64. Relative to upstream, it rose 11.44% and 9.07% respectively. The two new medians round to the same number. The lighter loads changed by less than 1% in either direction versus the previous revision. Three runs per configuration describe this machine and scene. They offer limited evidence about smaller differences.

### Measurement method

- The system used Windows, an AMD Ryzen 7 3700X and an NVIDIA GeForce RTX 3060. Each run launched a single local listen server and client on `gm_infmap` at 1280 × 720, with VSync, the FPS cap, audio and external addons disabled. Both builds reported `mat_antialias 8`, `mat_forceaniso 16`, `mat_dxlevel 95` and a 15 ms server tick. The launcher verified the addon Lua files against the selected Git revision.
- The camera at (7000, 0, 5000) looked along +X at frozen wooden crates centered at X = 10600 in the next chunk. Counts exclude the existing map prop. The upstream server had one terrain collider in this scene. Later builds had two. All runs waited for 25 terrain tiles, completed clouds and visible, replicated crates.
- There were 12 fresh launches per architecture, three per revision. The revision order varied between rounds. Each launch tested all loads in rotating order. After three seconds of warmup per load, the client recorded every frame interval for ten seconds. The harness checked positions, visibility, settings and frame continuity.
- LuaJIT and Python independently verified 128,541 x86 and 139,702 x64 frame intervals from 72 captures. FPS equals frames divided by elapsed seconds. P95 and P99 are nearest-rank frame times. Each column reports the median of three per-run values. FPS ranges show the lowest and highest runs for the new fork. No measured frames were trimmed.

## Generation and coordinate cost

The [standalone generation benchmark](README.md#generation-benchmark) used the same runner in 36 fresh LuaJIT processes. Each architecture ran all six orderings of three revisions with JIT enabled. The combined value is the median of six individual sums. The simulated workload covers 512 cloud rows, 1,267,209 rectangles and 25 terrain tiles with 540,000 vertices. It excludes engine rendering costs.

| Runtime | Revision | Clouds (s) | Terrain (s) | Combined (s) | Combined range (s) |
| --- | --- | ---: | ---: | ---: | ---: |
| x86 | `a1a00ed` | 2.1130 | 0.3190 | 2.4340 | 2.409–2.526 |
| x86 | `bfa3f5e` | 1.3625 | 0.3135 | 1.6780 | 1.627–2.094 |
| x86 | `9bfa3f3` | 1.7070 | 0.3090 | 2.0150 | 1.522–2.128 |
| x64 | `a1a00ed` | 1.5455 | 0.2880 | 1.8195 | 1.755–1.871 |
| x64 | `bfa3f5e` | 1.1330 | 0.2510 | 1.3965 | 1.312–1.471 |
| x64 | `9bfa3f3` | 1.1265 | 0.2710 | 1.3965 | 1.348–1.504 |

### Checking the x86 timing spread

The initial x86 combined median was 20.1% slower than the previous revision. That gap did not repeat in 12 additional pairs of fresh processes with alternating launch order. The previous revision had a median of 1.6635 s and the fork had a median of 1.6510 s. The fork was faster in eight pairs and slower in four.

Eight further runs of the same fork revision alone ranged from 1.538 to 2.130 s. Cloud times clustered around 1.23–1.36 s or 1.74–1.82 s, enough to move a six-run median between groups. Separate instrumentation counted 5,150 conversions while drawing the cloud layers and zero in terrain generation on both versions and architectures. The cause of the two timing groups remains uncertain. These runs do not establish a consistent x86 generation speed change.

### Native coordinate conversions

In the game, 10,030 coordinate cases per architecture matched the previous calculation exactly. Those cases include omitted chunks, shared input vectors, signed zeros, large offsets and positions adjacent to seams. Mutating the return value left the inputs intact.

For 100,000 conversions, median time went from 49.06 to 27.96 ms on x86 and 51.95 to 26.98 ms on x64. Each figure covers five timed batches after warmup, rotating the implementations. The two clients ran concurrently for this small test. Use the isolated FPS measurements above to assess whole-game performance.

## Compatibility checks

| Check | x86 | x64 |
| --- | ---: | ---: |
| Standalone regression checks | 162/162 | 162/162 |
| Wiremod ExtPP with mock E2 context | Passed | Passed |
| Exact noise and Gaussian samples per revision | 50,320 | 50,320 |
| Exact lattice comparisons per revision | 262,144 | 262,144 |
| Gameplay sessions plus profile and network checks | 12 + 9 | 12 + 9 |
| Airboat placements plus Sandbox menu spawn | 12 + 1 | 12 + 1 |
| Physgun cases plus two-player carries | 13 + 2 | 13 + 2 |
| Powered crossings with Jeep, Jalopy and Airboat | 9/9 | 9/9 |
| Walking and noclip crossings | 4/4 | 4/4 |
| Moving ragdoll wraps | 16/16 | 16/16 |
| Remote frames with a crate, Jeep and both ragdolls drawn once | 1556 | 243 |
| Vehicle camera corrections drawn | 223 | 242 |

- Loader, noise and callback comparisons covered `a1a00ed`, `6f5cac4` and `bfa3f5e`. The standalone checks also passed with Lua 5.4 as a secondary runtime. Additional fixtures compared clipping, clone scans, contact refresh, OBJ imports, render bounds, traces, sound, 30 water states and 501 sleeping props.
- Each game retained all 87 client and 126 server exports recorded for the earlier fixes. Each realm matched 101 sampled rows at single precision. Loopback sessions exercised moving assemblies in both directions at up to 500 props, permissions, audio, reconnects, swimming, cleanup, default planets and legacy planets.
- The isolated vehicle tests drew every scheduled camera correction. An additional x64 run under concurrent load showed a visible step when frame time exceeded 50 ms. The existing [vehicle camera guard](../lua/infmap/cl_inf_view.lua#L181) deliberately skips corrections above that threshold. This behavior remains unchanged.
- LuaJIT can produce last-bit differences even when comparing identical source as traces compile. Exact Gaussian comparisons keep those functions interpreted. The separate byte-level cloud and terrain checks used `-joff` on both sides and matched all 2,621,440 3D noise samples, 93,025 heights and 540,000 vertices. Timed benchmarks used normal JIT settings.
- These checks cover the tested Sandbox scenes and local networking. They cannot establish compatibility with every addon, custom map, machine or network condition.
