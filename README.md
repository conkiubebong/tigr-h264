# tigr-h264

Parse H.264 bitstreams and decode video frames.

## Capabilities

Install with `daomai install tigr-h264`. Imports: [`h264_bits` and 12 other entry points](MODULE_MAP.md#public-entry-points). No external Tigr packages. See the [consumer example](#import-after-installation).

| Task | Public API | Source owner |
| --- | --- | --- |
| Read RBSP bits, decode Exp-Golomb codes and split Annex B NAL units | `BitReader`, `br_u`, `br_ue`, `annexb_split` from `h264_bits` | `h264/bitstream/reader.tg` |
| Write escaped NAL units and inspect SPS, PPS and video metadata | `bw_emit_nal`, `parse_sps`, `parse_pps`, `h264_scan_stream` | `h264/bitstream/writer.tg`, `h264/bitstream/parameters.tg`, `h264/bitstream/inspection.tg` |
| Decode NAL units and export planar I420 or RGB frames | `H264Decoder`, `h264_decode_nal`, `h264_frame_i420`, `h264_frame_rgb` | `h264/decode/state.tg`, `h264/decode/decoder.tg`, `h264/decode/output.tg` |

The bitstream fixture runs on Windows x64 and Linux x64. The frame decoder supports a subset of H.264 and reports unsupported bitstream features. It handles decode-order output without B-slice reordering. The writer emits syntax and NAL units.

## Install

Run from the consumer project's directory.

```sh
daomai install tigr-h264
```

You can also pass the exact ZIP URL from the [latest release](https://github.com/conkiubebong/tigr-h264/releases/latest) to `daomai install`.

## Import after installation

Save this as `app.tg` in the same project where you ran `daomai install tigr-h264`.
The distribution is `tigr-h264`. `h264_bits` is the public import for reading bits
from a NAL unit's RBSP payload.

```tigr
from h264_bits import BitReader, br_load_bytes, br_u

reader = BitReader()
data: list[int] = [165, 128]
br_load_bytes(reader, data, 0, len(data))
print(br_u(reader, 8))
```

Run `daomai run app.tg`. The example prints `165` and needs no `--path` after installation.

| Public import | Purpose |
| --- | --- |
| `h264_bits` | Read RBSP bits and split Annex B streams. |
| `h264_bitwriter` | Write bits and emit NAL units. |
| `h264_params` | Parse SPS, PPS and slice headers. |
| `h264_info` | Inspect streams and report stream metadata. |
| `h264_decoder`, `h264_state` | Decode NAL units and manage decoder state. |
| `h264_output` | Extract decoded planes and convert frames to RGB. |
| `h264_cavlc`, `h264_deblock`, `h264_inter`, `h264_mb`, `h264_recon`, `h264_tables` | Access lower-level codec routines and tables. |

## Source checkout layout

The repository keeps the `h264_bits` entry in [`h264/exports/h264_bits.tg`](h264/exports/h264_bits.tg).
It re-exports `BitReader` and the reading functions from [`h264/bitstream/reader.tg`](h264/bitstream/reader.tg).
The release ZIP places `h264_bits.tg` and the other public entry files at its root
and keeps their implementations under `h264/`. When using a Git checkout directly,
add both the repository root and its `h264/exports` directory to the search paths.
Test fixtures and generators live in `tests/`. Diagnostic commands are in `tools/`.

## Test

The package has no external module dependencies. From a project where you ran `daomai install tigr-h264`, copy `tests/test_bits.tg` and `tests/support/h264_test.tg` into the project. Build and execute the reader/writer test directly from the installed package:

```sh
daomai build test_bits.tg --release -o module-test
./module-test
```

From this source checkout, the equivalent test uses the export and test-support paths:

```sh
daomai build tests/test_bits.tg --path . --path h264/exports --path tests/support --release -o module-test
./module-test
```

On Windows use `module-test.exe` for the output and executable. The suite checks bit reads, emulation prevention, Exp-Golomb coding and Annex B boundaries on Windows x64 and Linux x64. These checks exercise the bitstream API.

## Metadata and license

[update.json](update.json) records the release ZIP, SHA-256, public imports and dependencies.

[LICENSE-APACHE](LICENSE-APACHE), [LICENSE-MIT](LICENSE-MIT)
## API reference

### `h264_bits` consumer API

Import each symbol with `from h264_bits import <name>`.

| API | Behavior |
| --- | --- |
| `BitReader()` | Create an empty reader. `pos` tracks the bit offset, `limit` the payload length and `err` the read error flag. |
| `br_load_bytes` | Load a byte range, remove emulation-prevention bytes and reset the reader at the start of the RBSP payload. |
| `br_bit`, `br_u` | Read one bit or a fixed-width unsigned value. A read past the payload returns zero and sets `err`. |
| `br_ue`, `br_se`, `br_te`, `br_me` | Read unsigned, signed, truncated or mapped Exp-Golomb values. |
| `br_more_data`, `br_bits_left` | Check for remaining payload and count unread bits. |
| `br_peek16`, `br_skip` | Inspect the next 16 bits without consuming them, or advance the reader. |
| `br_align`, `br_byte_aligned` | Advance to or check the next byte boundary. |
| `annexb_split` | Find NAL unit ranges in an Annex B byte stream. |
| `nal_unit_type`, `nal_ref_idc`, `nal_forbidden_bit` | Extract individual fields from a NAL header byte. |
| `clz16` | Count leading zero bits in a 16-bit value. |

### Writer, stream inspection and parameter sets

Import the symbols from the module named in the first column.

| Import | Symbols | Behavior |
| --- | --- | --- |
| `h264_bitwriter` | `BitWriter`, `bw_reset`, `bw_bit_count` | Hold, clear or count bits in an MSB-first output buffer. |
| `h264_bitwriter` | `bw_bit`, `bw_u`, `bw_ue`, `bw_se`, `bw_te` | Append one bit, a fixed-width unsigned value or an unsigned, signed or truncated Exp-Golomb value. |
| `h264_bitwriter` | `bw_align_zero`, `bw_trailing`, `bw_emit_nal` | Zero-align a buffer, append the RBSP stop bit and alignment, or emit the Annex B start code, NAL header and escaped payload. |
| `h264_info` | `StreamInfo`, `h264_scan_stream`, `h264_print_info`, `profile_name` | Store inspection results, scan an Annex B stream, print its summary or convert profile flags to a profile name. |
| `h264_params` | `parse_sps`, `parse_pps`, `parse_slice_header` | Populate sequence parameters, picture parameters or the current slice state from a bitstream. |
| `h264_params` | `sps_width`, `sps_height`, `sps_store`, `sps_load`, `pps_store`, `pps_load` | Calculate cropped dimensions or transfer parameter records to and from the decoder's packed tables. |
| `h264_params` | `profile_has_chroma_info`, `skip_scaling_list` | Check whether a profile has the extra chroma syntax or advance past a scaling list. |

### Decode and export frames

Create `H264Decoder` from `h264_state`, call `h264_init` once, then feed NAL
ranges to `h264_decode_nal`. The input range starts at the NAL header, after
the Annex B start code. A return of `H264_PICTURE` means the output helpers
can read the latest decoded frame. Output lists are appended to, so pass an
empty list or clear the previous frame before reuse.

| Import | Symbols | Behavior |
| --- | --- | --- |
| `h264_state` | `H264Decoder`, `Sps`, `Pps`, `SliceHdr` | Hold the decode session, sequence parameters, picture parameters and current slice header. |
| `h264_state` | `H264_OK`, `H264_PICTURE`, `H264_ERR_*`, `UNSUP_*` | Interpret decoder return statuses and unsupported-feature reasons. |
| `h264_state` | `set_error`, `set_unsupported`, `unsup_name`, `fill_zeros`, `fill_value` | Record or describe decoder errors and initialize scratch lists. |
| `h264_state` | `MAX_*`, `MB_*`, `SLOT_*`, `SPS_STRIDE`, `PPS_STRIDE` | Describe decoder limits, macroblock and frame slot states, and packed parameter record sizes. |
| `h264_decoder` | `h264_init`, `h264_decode_nal`, `h264_reset` | Initialize scratch state, decode one NAL and reset in-flight pictures and references. |
| `h264_decoder` | `alloc_sequence`, `free_all_slots`, `compute_pic_nums`, `find_short`, `count_short`, `free_oldest_short`, `build_ref_list` | Manage the frame store and derive short-term references for a P slice. |
| `h264_decoder` | `abandon_picture`, `start_picture`, `decode_slice`, `finish_picture` | Manage picture and slice stages, including filtering and publishing a completed frame. |
| `h264_output` | `h264_frame_y`, `h264_frame_u`, `h264_frame_v`, `h264_frame_i420` | Append cropped luma, either chroma plane or all three planes in I420 order. |
| `h264_output` | `h264_chroma_width`, `h264_chroma_height`, `h264_frame_size_i420`, `h264_compare_i420` | Query plane dimensions or frame size, or compare the current frame with reference I420 bytes. |
| `h264_output` | `h264_frame_rgb`, `yuv420_to_rgb`, `MATRIX_BT601`, `MATRIX_BT709` | Convert a frame or explicit planes to RGB using the selected color matrix and range. |
| `h264_output` | `pgm_row`, `print_pgm`, `print_ppm`, `write_pgm`, `write_ppm` | Format a grayscale row or emit a plain PGM/PPM image to standard output or a file. |

### Codec building blocks

| Import | Symbols | Behavior |
| --- | --- | --- |
| `h264_cavlc` | `bit_length`, `vlc_build`, `vlc_get`, `cavlc_init`, `cavlc_residual` | Measure an integer's bit width, construct and query variable-length decode tables and parse residual coefficients. |
| `h264_deblock` | `bs_inner`, `clip51`, `db_tc0`, `db_luma`, `db_chroma`, `deblock_mb`, `deblock_picture` | Compute boundary strength and clipping thresholds or apply the loop filter to planes, macroblocks or a picture. |
| `h264_inter` | `median3`, `mv_predict`, `mv_predict_skip`, `mv_store` | Calculate or record partition motion vectors. |
| `h264_inter` | `mc_copy`, `mc_copy_within`, `mc_fetch_patch`, `mc_put`, `mc_put_avg`, `mc_filt_h`, `mc_filt_v`, `mc_filt_hv`, `mc_luma`, `mc_chroma_plane`, `mc_partition` | Copy, interpolate or combine reference samples for motion compensation. |
| `h264_mb` | `mb_begin`, `neighbour_i4_mode`, `luma_nc`, `chroma_nc`, `chroma_qp`, `read_qp_delta`, `read_ref_idx`, `inter_part` | Prepare macroblock state and resolve neighbors, quantization, reference indices and partition data. |
| `h264_mb` | `parse_residual`, `add_luma_block`, `add_luma_residual`, `add_chroma_residual` | Parse residual coefficients and apply them to predicted samples. |
| `h264_mb` | `decode_intra_mb`, `decode_inter_mb`, `decode_ipcm`, `decode_skip_mb`, `decode_mb`, `decode_slice_data` | Decode the respective macroblock modes or process the macroblocks in a slice. |
| `h264_recon` | `I4_*`, `clip255`, `idct4x4_add`, `idct_dc_add`, `luma_dc_transform`, `chroma_dc_transform`, `chroma_dc_block`, `pred4x4`, `pred16x16`, `pred_chroma8x8` | Select intra prediction modes, clip samples, apply inverse transforms and write predicted blocks. |
| `h264_tables` | `BLK_*`, `CBP_*`, `CHROMA_QP`, `CLZ4`, `CT*`, `DB_*`, `NORM_ADJUST`, `POS_CLASS`, `RUN_*`, `TZ*`, `ZIGZAG4` | Look up block positions, coded block patterns, quantizers, VLC codes, filter thresholds and coefficient scan order. |

### Source signature index

The following signatures are grouped by implementation file. Use the public entry files in `h264/exports/` to see which names each import exposes.

### `h264/bitstream/inspection.tg`

- `def profile_name(profile_idc: int, constraint_flags: int) -> str:`
- `def h264_scan_stream(data: list[int], info: StreamInfo, verbose: int):`
- `def h264_print_info(info: StreamInfo):`

### `h264/bitstream/parameters.tg`

- `def skip_scaling_list(r: BitReader, size: int):`
- `def profile_has_chroma_info(p: int) -> bool:`
- `def parse_sps(r: BitReader, s: Sps) -> int:`
- `def sps_width(s: Sps) -> int:`
- `def sps_height(s: Sps) -> int:`
- `def sps_store(tab: list[int], s: Sps):`
- `def sps_load(tab: list[int], sps_id: int, s: Sps):`
- `def parse_pps(r: BitReader, p: Pps) -> int:`
- `def pps_store(tab: list[int], p: Pps):`
- `def pps_load(tab: list[int], pps_id: int, p: Pps):`
- `def parse_slice_header(d: H264Decoder, nal_type: int, ref_idc: int) -> int:`

### `h264/bitstream/reader.tg`

- `def br_load_bytes(r: BitReader, src: list[int], start: int, end: int):`
- `def br_bits_left(r: BitReader) -> int:`
- `def br_more_data(r: BitReader) -> bool:`
- `def br_byte_aligned(r: BitReader) -> bool:`
- `def br_align(r: BitReader):`
- `def br_peek16(r: BitReader) -> int:`
- `def br_skip(r: BitReader, n: int):`
- `def br_bit(r: BitReader) -> int:`
- `def br_u(r: BitReader, n: int) -> int:`
- `def clz16(v: int) -> int:`
- `def br_ue(r: BitReader) -> int:`
- `def br_se(r: BitReader) -> int:`
- `def br_te(r: BitReader, max_value: int) -> int:`
- `def br_me(r: BitReader, intra: bool) -> int:`
- `def annexb_split(data: list[int], starts: list[int], ends: list[int]) -> int:`
- `def nal_forbidden_bit(b: int) -> int:`
- `def nal_ref_idc(b: int) -> int:`
- `def nal_unit_type(b: int) -> int:`

### `h264/bitstream/writer.tg`

- `def bw_reset(w: BitWriter):`
- `def bw_bit(w: BitWriter, b: int):`
- `def bw_u(w: BitWriter, n: int, v: int):`
- `def bw_ue(w: BitWriter, v: int):`
- `def bw_se(w: BitWriter, v: int):`
- `def bw_te(w: BitWriter, max_value: int, v: int):`
- `def bw_bit_count(w: BitWriter) -> int:`
- `def bw_align_zero(w: BitWriter):`
- `def bw_trailing(w: BitWriter):`
- `def bw_emit_nal(w: BitWriter, out: list[int], nal_ref_idc: int, nal_type: int):`

### `h264/decode/deblock.tg`

- `def db_tc0(index_a: int, bs: int) -> int:`
- `def db_luma(plane: list[int], q0i: int, step: int, lstep: int, bs: int, alpha: int, beta: int, tc0: int):`
- `def db_chroma(plane: list[int], q0i: int, step: int, lstep: int, bs: int, alpha: int, beta: int, tc0: int):`
- `def clip51(v: int) -> int:`
- `def bs_inner(d: H264Decoder, g: int, p: int) -> int:`
- `def deblock_mb(d: H264Decoder, mb: int):`
- `def deblock_picture(d: H264Decoder):`

### `h264/decode/decoder.tg`

- `def h264_init(d: H264Decoder):`
- `def alloc_sequence(d: H264Decoder, nslots: int):`
- `def free_all_slots(d: H264Decoder):`
- `def compute_pic_nums(d: H264Decoder, cur_frame_num: int):`
- `def find_short(d: H264Decoder, pic_num: int) -> int:`
- `def count_short(d: H264Decoder) -> int:`
- `def free_oldest_short(d: H264Decoder):`
- `def build_ref_list(d: H264Decoder) -> int:`
- `def abandon_picture(d: H264Decoder):`
- `def start_picture(d: H264Decoder, nal_type: int, ref_idc: int) -> int:`
- `def finish_picture(d: H264Decoder):`
- `def decode_slice(d: H264Decoder, nal_type: int, ref_idc: int) -> int:`
- `def h264_decode_nal(d: H264Decoder, data: list[int], start: int, end: int) -> int:`
- `def h264_reset(d: H264Decoder):`

### `h264/decode/inter_prediction.tg`

- `def median3(a: int, b: int, c: int) -> int:`
- `def mv_predict(d: H264Decoder, bx: int, by: int, w4: int, ref: int, mode: int):`
- `def mv_predict_skip(d: H264Decoder):`
- `def mv_store(d: H264Decoder, bx: int, by: int, w4: int, h4: int, ref: int, slot: int, mx: int, my: int):`
- `def mc_copy(src: list[int], sb: int, ss: int, out: list[int], w: int, h: int):`
- `def mc_filt_h(src: list[int], sb: int, ss: int, out: list[int], w: int, h: int):`
- `def mc_filt_v(src: list[int], sb: int, ss: int, out: list[int], w: int, h: int):`
- `def mc_filt_hv(src: list[int], sb: int, ss: int, mid: list[int], out: list[int], w: int, h: int):`
- `def mc_put(dst: list[int], db: int, ds: int, a: list[int], w: int, h: int):`
- `def mc_put_avg(dst: list[int], db: int, ds: int, a: list[int], b: list[int], w: int, h: int):`
- `def mc_fetch_patch(pool: list[int], sbase: int, pw_pic: int, ph_pic: int, x0: int, y0: int, patch: list[int], w: int, h: int):`
- `def mc_copy_within(pool: list[int], sb: int, db: int, stride: int, w: int, h: int):`
- `def mc_luma(d: H264Decoder, slot: int, x0: int, y0: int, w: int, h: int, mx: int, my: int):`
- `def mc_chroma_plane(pool: list[int], sbase: int, dbase: int, cw: int, ch: int, x0: int, y0: int, w: int, h: int, mx: int, my: int):`
- `def mc_partition(d: H264Decoder, bx: int, by: int, w4: int, h4: int, slot: int, mx: int, my: int):`

### `h264/decode/macroblock.tg`

- `def chroma_qp(qp: int, offset: int) -> int:`
- `def mb_begin(d: H264Decoder, mb: int):`
- `def luma_nc(d: H264Decoder, bx: int, by: int, g: int) -> int:`
- `def chroma_nc(nz: list[int], cx: int, cy: int, c: int, stride: int, avail_a: int, avail_b: int) -> int:`
- `def parse_residual(d: H264Decoder, cbp: int, i16: int) -> int:`
- `def add_luma_block(d: H264Decoder, sb: int):`
- `def add_luma_residual(d: H264Decoder):`
- `def add_chroma_residual(d: H264Decoder):`
- `def read_qp_delta(d: H264Decoder) -> int:`
- `def decode_ipcm(d: H264Decoder, mb: int) -> int:`
- `def neighbour_i4_mode(d: H264Decoder, nb_mb: int, g_nb: int, inside: bool, avail: int) -> int:`
- `def decode_intra_mb(d: H264Decoder, mb: int, mbt: int) -> int:`
- `def inter_part(d: H264Decoder, bx: int, by: int, w4: int, h4: int, ref: int, mode: int) -> int:`
- `def read_ref_idx(d: H264Decoder) -> int:`
- `def decode_inter_mb(d: H264Decoder, mb: int, mbt: int) -> int:`
- `def decode_skip_mb(d: H264Decoder, mb: int) -> int:`
- `def decode_mb(d: H264Decoder, mb: int) -> int:`
- `def decode_slice_data(d: H264Decoder) -> int:`

### `h264/decode/output.tg`

- `def h264_frame_y(d: H264Decoder, out: list[int]) -> int:`
- `def h264_chroma_width(d: H264Decoder) -> int:`
- `def h264_chroma_height(d: H264Decoder) -> int:`
- `def h264_frame_u(d: H264Decoder, out: list[int]) -> int:`
- `def h264_frame_v(d: H264Decoder, out: list[int]) -> int:`
- `def h264_frame_i420(d: H264Decoder, out: list[int]) -> int:`
- `def h264_frame_size_i420(d: H264Decoder) -> int:`
- `def h264_compare_i420(d: H264Decoder, ref: list[int], off: int) -> int:`
- `def yuv420_to_rgb(yp: list[int], up: list[int], vp: list[int], w: int, h: int, rgb: list[int], matrix: int, full_range: int):`
- `def pgm_row(plane: list[int], off: int, n: int) -> str:`
- `def print_pgm(plane: list[int], w: int, h: int):`
- `def print_ppm(rgb: list[int], w: int, h: int):`
- `def write_pgm(path: str, plane: list[int], w: int, h: int):`
- `def write_ppm(path: str, rgb: list[int], w: int, h: int):`
- `def h264_frame_rgb(d: H264Decoder, rgb: list[int], matrix: int, full_range: int):`

### `h264/decode/reconstruction.tg`

- `def clip255(v: int) -> int:`
- `def idct4x4_add(coef: list[int], co: int, plane: list[int], po: int, stride: int):`
- `def idct_dc_add(dc: int, plane: list[int], po: int, stride: int):`
- `def luma_dc_transform(c: list[int], qp: int):`
- `def chroma_dc_transform(c: list[int], co: int, qpc: int):`
- `def pred4x4(plane: list[int], po: int, stride: int, mode: int, has_left: int, has_top: int, has_tl: int, has_tr: int, e: list[int]) -> int:`
- `def pred16x16(plane: list[int], po: int, stride: int, mode: int, has_left: int, has_top: int, has_tl: int) -> int:`
- `def chroma_dc_block(plane: list[int], po: int, stride: int, bx: int, by: int, has_left: int, has_top: int):`
- `def pred_chroma8x8(plane: list[int], po: int, stride: int, mode: int, has_left: int, has_top: int, has_tl: int) -> int:`

### `h264/decode/state.tg`

- `def fill_zeros(out: list[int], n: int):`
- `def fill_value(out: list[int], n: int, v: int):`
- `def set_error(d: H264Decoder, code: int, msg: str) -> int:`
- `def set_unsupported(d: H264Decoder, reason: int, msg: str) -> int:`
- `def unsup_name(reason: int) -> str:`

### `h264/entropy/cavlc.tg`

- `def bit_length(v: int) -> int:`
- `def vlc_build(vlc: list[int], lens: list[int], codes: list[int], off: int, n: int) -> int:`
- `def vlc_get(r: BitReader, vlc: list[int], base: int) -> int:`
- `def cavlc_init(d: H264Decoder):`
- `def cavlc_residual(d: H264Decoder, nc: int, max_coeff: int) -> int:`


## Module map

See [MODULE_MAP.md](MODULE_MAP.md) for source ownership, public API signatures and import/dependency edges.

