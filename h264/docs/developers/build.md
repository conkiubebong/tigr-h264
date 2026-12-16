# Source layout, tests and tools

## Source checkout layout

- The public entry files (`h264_bits.tg` and the other `h264_*.tg`) are at the repository root and re-export from the implementation.
- The implementation is in `h264/bitstream/`, `h264/entropy/` and `h264/decode/`. `h264/__init__.tg` is the `h264` main entry.
- Test fixtures and generators are in `tests/`, diagnostic commands in `tools/`.

When you use a checkout directly, add the repository root to the search path. `update.json` at the repository root records the release ZIP, SHA-256, public imports and dependencies.

## Test

From the repository root:

```sh
daomai build tests/test_bits.tg --path . --path tests/support --strict --release -o module-test
./module-test
daomai build tests/test_limits.tg --path . --path tests/support --strict --release -o limits-test
./limits-test
```

On Windows use `module-test.exe` and `limits-test.exe`. The suites cover bit reads, emulation prevention, Exp-Golomb coding, Annex B boundaries, decoded picture buffer limits and sequence allocation.

`tests/gen_enc_vectors.tg` is a generator, not a test: it prints the streams of the test-vector encoder in `tests/support/` as hexadecimal text.

To test an installed package, copy `tests/test_bits.tg` and `tests/support/h264_test.tg` from a checkout into the project where you ran `daomai install tigr_h264`, then build `test_bits.tg` without `--path`.

## Tools

```sh
daomai build tools/h264_dump.tg --path . --release -o h264_dump
daomai build tools/h264_time.tg --path . --release -o h264_time
```

| Command | Output |
| --- | --- |
| `h264_dump <file.h264> [first [count [step [matrix [full_range]]]]]` | Selected pictures as plain PPM images on standard output. Defaults: first 0, count 1, step 1, matrix 601, full range 0. |
| `h264_time <file.h264> [passes]` | One `TIME` line with picture size, picture and error counts and milliseconds per picture. |
