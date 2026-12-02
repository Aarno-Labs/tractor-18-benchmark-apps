# Sample libraries and results

This repository holds what the coverage pipeline needs about each library it
runs on, two worked samples, and the record of an evaluation on sixteen
libraries.

## Layout

| Path | What it is |
|---|---|
| `hybrid/archives/<app>/` | A library's source, as upstream ships it, and the Makefile that builds it with a harness. |
| `hybrid/apps/<app>/base/` | The build entry point for that library and its (initially empty) seed corpus. |
| `hybrid/scripts/` | The shared build rules: instrumented, coverage and plain builds. |
| `samples/<name>/` | For a sample: the harness the pipeline wrote, its tests, and the final results. |
| `results/sixteen-apps.md` | Results of the November 2026 runs on sixteen C libraries. |

`<app>` is `tractor-<name>_flipper_test`, the name the pipeline gives a library
registered as `<name>`.

## The samples

| Sample | Library source | Licence |
|---|---|---|
| `json-h` | [sheredom/json.h](https://github.com/sheredom/json.h) at commit `59ec5987`, unmodified | Unlicense |
| `libcsv` | [rgamble/libcsv](https://github.com/rgamble/libcsv) at commit `b1d52128` (version 3.0.3), `csv.h` and `libcsv.c` unmodified | LGPL-2.1, text in `hybrid/archives/tractor-libcsv_flipper_test/COPYING` |

Each `samples/<name>/` has:

- `harness.c`, `tests/`, `CONSTANTS`: the harness the model wrote from the
  library's source and public header, and the test inputs it wrote with it.
- `results/phase3.json`: the coverage readout after AFL++.
- `results/phase4.json`: the final account, one row per branch direction that
  AFL++ left uncovered, with its status and the reason given.
- `results/report.txt`: the same account as text.
- `results/seeds/`: the inputs found after AFL++ that cover further directions.

The AFL++ corpus is not kept; a replay regenerates it.

## Replaying a sample

From the pipeline repository, with this repository at `$BENCHMARK_APPS_HOME`:

    onboarding/input_first/onboard.py json-h \
        --harness-from $BENCHMARK_APPS_HOME/samples/json-h

This builds the saved harness, runs AFL++, prints the readout and runs the
DIODE stage. It needs no model; with a model key the final pass runs as well.
Expect the readout to match `results/phase3.json`; the final account depends
on the model and varies from run to run.

## Adding your own library

See `docker/onboard-new-app.md` in the pipeline repository: `new_app.py`
writes the entries under `hybrid/` for you.
