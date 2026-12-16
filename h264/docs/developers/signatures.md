# Source signature index

Function signatures grouped by implementation file (paths from the repository root). The [module map](../../MODULE_MAP.md#public-entry-points) shows which public import exposes each file, and the [documentation index](../README.md) explains how to use them.

## `h264/bitstream/inspection.tg`

- `def profile_name(profile_idc: int, constraint_flags: int) -> str:`
- `def h264_scan_stream(data: list[int], info: StreamInfo, verbose: int):`
- `def h264_print_info(info: StreamInfo):`

## `h264/bitstream/parameters.tg`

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

## `h264/bitstream/reader.tg`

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

## `h264/bitstream/writer.tg`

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

## `h264/decode/deblock.tg`

- `def db_tc0(index_a: int, bs: int) -> int:`
- `def db_luma(plane: list[int], q0i: int, step: int, lstep: int, bs: int, alpha: int, beta: int, tc0: int):`
- `def db_chroma(plane: list[int], q0i: int, step: int, lstep: int, bs: int, alpha: int, beta: int, tc0: int):`
- `def clip51(v: int) -> int:`
- `def bs_inner(d: H264Decoder, g: int, p: int) -> int:`
- `def deblock_mb(d: H264Decoder, mb: int):`
- `def deblock_picture(d: H264Decoder):`

## `h264/decode/decoder.tg`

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
- `def h264_release_frames(d: H264Decoder) -> None:`
- `def h264_reset(d: H264Decoder):`

## `h264/decode/inter_prediction.tg`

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

## `h264/decode/macroblock.tg`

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

## `h264/decode/output.tg`

- `def h264_frame_y(d: H264Decoder, out: list[int]) -> int:`
- `def h264_chroma_width(d: H264Decoder) -> int:`
- `def h264_chroma_height(d: H264Decoder) -> int:`
- `def h264_frame_u(d: H264Decoder, out: list[int]) -> int:`
- `def h264_frame_v(d: H264Decoder, out: list[int]) -> int:`
- `def h264_frame_i420(d: H264Decoder, out: list[int]) -> int:`
- `def h264_frame_i420_into(d: H264Decoder, out: list[int], off: int) -> int:`
- `def h264_frame_size_i420(d: H264Decoder) -> int:`
- `def h264_compare_i420(d: H264Decoder, ref: list[int], off: int) -> int:`
- `def yuv420_to_rgb(yp: list[int], up: list[int], vp: list[int], w: int, h: int, rgb: list[int], matrix: int, full_range: int):`
- `def pgm_row(plane: list[int], off: int, n: int) -> str:`
- `def print_pgm(plane: list[int], w: int, h: int):`
- `def print_ppm(rgb: list[int], w: int, h: int):`
- `def write_pgm(path: str, plane: list[int], w: int, h: int):`
- `def write_ppm(path: str, rgb: list[int], w: int, h: int):`
- `def h264_frame_rgb(d: H264Decoder, rgb: list[int], matrix: int, full_range: int):`
- `def h264_frame_rgb_into(d: H264Decoder, rgb: list[int], off: int, matrix: int, full_range: int) -> int:`
- `def yuv_rgb_core(yp: list[int], yb: int, ys: int, up: list[int], vp: list[int], cb: int, cs: int, w: int, h: int, rgb: list[int], ro: int, matrix: int, full_range: int):`

## `h264/decode/reconstruction.tg`

- `def clip255(v: int) -> int:`
- `def idct4x4_add(coef: list[int], co: int, plane: list[int], po: int, stride: int):`
- `def idct_dc_add(dc: int, plane: list[int], po: int, stride: int):`
- `def luma_dc_transform(c: list[int], qp: int):`
- `def chroma_dc_transform(c: list[int], co: int, qpc: int):`
- `def pred4x4(plane: list[int], po: int, stride: int, mode: int, has_left: int, has_top: int, has_tl: int, has_tr: int, e: list[int]) -> int:`
- `def pred16x16(plane: list[int], po: int, stride: int, mode: int, has_left: int, has_top: int, has_tl: int) -> int:`
- `def chroma_dc_block(plane: list[int], po: int, stride: int, bx: int, by: int, has_left: int, has_top: int):`
- `def pred_chroma8x8(plane: list[int], po: int, stride: int, mode: int, has_left: int, has_top: int, has_tl: int) -> int:`

## `h264/decode/state.tg`

- `def fill_zeros(out: list[int], n: int):`
- `def fill_value(out: list[int], n: int, v: int):`
- `def set_error(d: H264Decoder, code: int, msg: str) -> int:`
- `def set_unsupported(d: H264Decoder, reason: int, msg: str) -> int:`
- `def unsup_name(reason: int) -> str:`

## `h264/entropy/cavlc.tg`

- `def bit_length(v: int) -> int:`
- `def vlc_build(vlc: list[int], lens: list[int], codes: list[int], off: int, n: int) -> int:`
- `def vlc_get(r: BitReader, vlc: list[int], base: int) -> int:`
- `def cavlc_init(d: H264Decoder):`
- `def cavlc_residual(d: H264Decoder, nc: int, max_coeff: int) -> int:`
