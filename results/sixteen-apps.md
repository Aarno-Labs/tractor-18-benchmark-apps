# Results on sixteen C libraries

The pipeline was run on sixteen small C libraries in November 2026, each from
its source and public header alone: the model wrote the harness, AFL++ ran
until it stopped finding new branch directions, and the model then settled
what was left. This page is the record of those runs. Only json-h and libcsv
ship as samples in this repository; see `samples/`.

| Library | Covered / total | Impossible (by class) | Crash | Special | API gap | Unresolved | Model USD | DIODE: tried / given |
|---|---|---|---|---|---|---|---|---|
| json-h | 1214 / 1244 | 30 (dead 21, fault_only 5, null_check 4) | 0 | 0 | 0 | 0 | 2.71 | 10 / 30 |
| tulip | 2342 / 2448 | 106 (fault_only 56, dead 49, null_check 1) | 0 | 0 | 0 | 0 | 2.20 | 14 / 106 |
| libzahl | 1002 / 1064 | 55 (dead 42, fault_only 9, infeasible 4) | 1 | 6 | 0 | 0 | 4.14 | 4 / 62 |
| binn | 1230 / 1346 | 116 (null_check 77, dead 23, internal_only 8, fault_only 7, infeasible 1) | 0 | 0 | 0 | 0 | 3.33 | 33 / 116 |
| lodepng | 2935 / 3244 | 309 (fault_only 188, dead 51, cpp 50, infeasible 17, null_check 3) | 0 | 0 | 0 | 0 | 16.13 | 32 / 309 |
| url-h | 169 / 190 | 21 (internal_only 8, fault_only 5, dead 5, null_check 3) | 0 | 0 | 0 | 0 | 0.57 | 2 / 21 |
| libcsv | 278 / 352 | 71 (null_check 42, dead 22, infeasible 6, fault_only 1) | 1 | 2 | 0 | 0 | 1.57 | 16 / 74 |
| hiredis | 1750 / 2136 | 353 (dead 180, fault_only 119, infeasible 40, null_check 13, internal_only 1) | 15 | 9 | 9 | 0 | 31.77 | 39 / 386 |
| genann | 108 / 118 | 5 (infeasible 3, fault_only 2) | 1 | 4 | 0 | 0 | 0.69 | 0 / 10 |
| binn2 | 1229 / 1346 | 117 (null_check 74, dead 24, fault_only 10, internal_only 9) | 0 | 0 | 0 | 0 | 2.27 | 31 / 117 |
| rgba | 168 / 168 | 0 | 0 | 0 | 0 | 0 | 0.00 |  |
| fzy | 67 / 70 | 3 (null_check 2, dead 1) | 0 | 0 | 0 | 0 | 0.29 | 1 / 3 |
| lil | 1595 / 1692 | 92 (dead 75, fault_only 13, null_check 3, infeasible 1) | 1 | 0 | 3 | 1 | 6.80 | 58 / 97 |
| qrencode | 1004 / 1196 | 188 (fault_only 99, dead 64, null_check 15, internal_only 10) | 0 | 4 | 0 | 0 | 5.59 | 31 / 192 |
| bzip2 | 1905 / 2124 | 215 (dead 134, fault_only 78, internal_only 3) | 0 | 0 | 4 | 0 | 11.81 | 30 / 219 |
| minilisp | 347 / 366 | 16 (dead 11, fault_only 3, infeasible 2) | 0 | 1 | 0 | 2 | 1.27 | 2 / 19 |
| **total** | 17343 / 19104 | 1697 | 19 | 26 | 16 | 3 | 91.15 | 303 / 1761 |

## Reading the table

- **Covered / total** counts branch directions of the library alone (the
  harness is excluded), as `llvm-cov` reports them: each two-way branch has a
  true and a false direction. Covered means an input in the final corpus takes
  it; this is always measured, never claimed.
- **Impossible** are directions the model says no input through the public API
  can take, with its reason class: `dead` (ruled out by the code around it),
  `fault_only` (needs an allocation or I/O failure), `null_check` (a guard the
  API contract forbids triggering), `infeasible`, `internal_only`, `cpp`
  (compiled out). These are the model's claims with a written reason per
  direction, not proofs.
- **Crash** are directions only reached by an input that crashes the library;
  **Special** need a particular environment; **API gap** need a call sequence
  the harness does not make; **Unresolved** got no answer.
- **Model USD** is the model cost of the final pass, not of writing the harness.
- **DIODE: tried / given** is the number of the remaining directions DIODE
  attempted with a solver, of those handed to it. In these runs it produced an
  input for none of them, so no `impossible` claim was refuted by DIODE. The
  rest were not attempted: no input reached the branch with a condition that
  depends on the input.

## Limits of this record

- The model pass is not repeatable run to run. A second run of json-h with a
  freshly written harness reached the same 1181 directions after AFL++ but
  closed at 1183 covered, calling `dead` 31 directions that the run in this
  table covered with inputs. Treat `impossible` rows as claims to review.
- The libcsv row was measured on a copy of libcsv 3.0.3 that differed from
  upstream in four lines. The libcsv sample in `samples/` is a later run on
  the upstream source, with a harness written for it: 265 of 354 directions
  covered, 79 impossible, 9 special, 1 API gap, 0 unresolved.
- The json-h sample in `samples/` is a rerun of the json-h harness of this
  table from an empty work area: the same 1214 of 1244 and 30 impossible.
