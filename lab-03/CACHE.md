# Cache · cold vs warm

Same commit (`81ee664`), `workflow_dispatch` (builds only: no push, no QA), all caches of `refs/heads/lab-03` deleted before the cold run.

| job | cold | warm |
|---|---|---|
| `build / test` (pip download cache, `actions/cache`) | 12s | 11s |
| `build / image` (BuildKit layers, `type=gha,mode=max`) | 1m 7s | 17s |
| whole run | 1m 27s | 37s |

The cache saved 50s a run (57% faster). The layer cache did the work: on the warm run 7 build steps came back `CACHED`, including `pip install` in the build stage, so the image job went from 1m 7s to 17s. The pip cache was an exact hit (`Cache restored from key: pip-Linux-3.12-8f368dd…`) but saved about 1s: the three dependencies are a few MB, so the download it skips is smaller than the runner-to-runner noise.

Runs: cold [48088009049](https://github.com/Daria-Korotych/catshop-labs/actions/runs/48088009049), warm [48088422943](https://github.com/Daria-Korotych/catshop-labs/actions/runs/48088422943).
