# Decoding

## Steps

1. Split the Annex B stream with `annexb_split` from `h264_bits`.
2. Create `H264Decoder()` from `h264_state` and call `h264_init` on it once.
3. Pass each NAL unit to `h264_decode_nal`. The range starts at the NAL header byte, after the start code.
4. When it returns `H264_PICTURE`, read the picture before the next call.

| Return value | Meaning |
| --- | --- |
| `H264_PICTURE` (1) | this NAL unit completed a picture |
| `H264_OK` (0) | nothing to show yet |
| negative | the negated `H264_ERR_*` code; see [errors](supported-streams.md#errors) |

A picture is finished as soon as its last macroblock is decoded, so there is no output delay and pictures come out in decoding order. `out_width`, `out_height` (after cropping), `out_frame_num`, `out_poc`, `out_idr` and `pictures` describe the result. `out_poc` is computed for `pic_order_cnt_type` 0 and 2; for type 1 it is 0.

## Reading a picture

The `h264_output` functions append to the list you pass, so use an empty list for each frame. Call them only after a picture has been returned.

```tigr
import fs
from h264_bits import annexb_split
from h264_state import H264Decoder, H264_PICTURE
from h264_decoder import h264_init, h264_decode_nal
from h264_output import h264_frame_rgb, write_ppm, MATRIX_BT601

def main() -> None:
    data: list[int] = fs.read_bytes("input.h264")
    starts: list[int] = []
    ends: list[int] = []
    count = annexb_split(data, starts, ends)

    decoder = H264Decoder()
    h264_init(decoder)
    i = 0
    while i < count:
        if h264_decode_nal(decoder, data, starts[i], ends[i]) == H264_PICTURE:
            rgb: list[int] = []
            h264_frame_rgb(decoder, rgb, MATRIX_BT601, 0)
            write_ppm("first.ppm", rgb, decoder.out_width, decoder.out_height)
            return
        i = i + 1
    print("no picture decoded")

main()
```

| Symbols | Behavior |
| --- | --- |
| `h264_frame_y`, `h264_frame_u`, `h264_frame_v`, `h264_frame_i420` | Append cropped luma, either chroma plane or all three planes in I420 order. |
| `h264_chroma_width`, `h264_chroma_height`, `h264_frame_size_i420` | Query plane dimensions or frame size. |
| `h264_compare_i420` | Compare the current frame with reference I420 bytes. Returns the number of differing samples, or -1 if the reference is too short, and prints the first difference. |
| `h264_frame_i420_into`, `h264_frame_rgb_into` | The same output written by index into a list that the caller allocates once (`[0] * n`) and reuses. About 7 times (I420) and 5 times (RGB) faster than appending, and no per-frame allocation. |
| `h264_frame_rgb`, `yuv420_to_rgb`, `MATRIX_BT601`, `MATRIX_BT709` | Convert a frame or explicit planes to RGB with the chosen matrix and range (0 = limited, 1 = full). Chroma uses the nearest sample. |
| `pgm_row`, `print_pgm`, `print_ppm`, `write_pgm`, `write_ppm` | Format a grayscale row or emit a plain (text) PGM or PPM image to standard output or a file. |

## A complete program without an input file

This builds a 16x16 stream with the [bit writer](bitstream.md#writing) and decodes it. It prints `16x16, 384 bytes of I420` and `first pixel: 128 128 128`.

```tigr
from h264_bitwriter import BitWriter, bw_u, bw_ue, bw_se, bw_bit, bw_align_zero, bw_trailing, bw_emit_nal
from h264_bits import annexb_split
from h264_state import H264Decoder, H264_PICTURE
from h264_decoder import h264_init, h264_decode_nal
from h264_output import h264_frame_i420, h264_frame_rgb, MATRIX_BT601

def build_stream(out: list[int]) -> None:
    """A 16x16 Constrained Baseline picture made of one I_PCM macroblock."""
    w = BitWriter()

    # Sequence parameter set
    bw_u(w, 8, 66)          # profile_idc: Baseline
    bw_u(w, 8, 64)          # constraint flags
    bw_u(w, 8, 10)          # level_idc
    bw_ue(w, 0)             # seq_parameter_set_id
    bw_ue(w, 0)             # log2_max_frame_num_minus4
    bw_ue(w, 2)             # pic_order_cnt_type
    bw_ue(w, 1)             # max_num_ref_frames
    bw_bit(w, 0)            # gaps_in_frame_num_value_allowed_flag
    bw_ue(w, 0)             # pic_width_in_mbs_minus1
    bw_ue(w, 0)             # pic_height_in_map_units_minus1
    bw_bit(w, 1)            # frame_mbs_only_flag
    bw_bit(w, 1)            # direct_8x8_inference_flag
    bw_bit(w, 0)            # frame_cropping_flag
    bw_bit(w, 0)            # vui_parameters_present_flag
    bw_trailing(w)
    bw_emit_nal(w, out, 3, 7)

    # Picture parameter set
    bw_ue(w, 0)             # pic_parameter_set_id
    bw_ue(w, 0)             # seq_parameter_set_id
    bw_bit(w, 0)            # entropy_coding_mode_flag: CAVLC
    bw_bit(w, 0)            # bottom_field_pic_order_in_frame_present_flag
    bw_ue(w, 0)             # num_slice_groups_minus1
    bw_ue(w, 0)             # num_ref_idx_l0_default_active_minus1
    bw_ue(w, 0)             # num_ref_idx_l1_default_active_minus1
    bw_bit(w, 0)            # weighted_pred_flag
    bw_u(w, 2, 0)           # weighted_bipred_idc
    bw_se(w, 0)             # pic_init_qp_minus26
    bw_se(w, 0)             # pic_init_qs_minus26
    bw_se(w, 0)             # chroma_qp_index_offset
    bw_bit(w, 0)            # deblocking_filter_control_present_flag
    bw_bit(w, 0)            # constrained_intra_pred_flag
    bw_bit(w, 0)            # redundant_pic_cnt_present_flag
    bw_trailing(w)
    bw_emit_nal(w, out, 3, 8)

    # IDR slice
    bw_ue(w, 0)             # first_mb_in_slice
    bw_ue(w, 7)             # slice_type: I
    bw_ue(w, 0)             # pic_parameter_set_id
    bw_u(w, 4, 0)           # frame_num
    bw_ue(w, 0)             # idr_pic_id
    bw_bit(w, 0)            # no_output_of_prior_pics_flag
    bw_bit(w, 0)            # long_term_reference_flag
    bw_se(w, 0)             # slice_qp_delta
    bw_ue(w, 25)            # mb_type: I_PCM
    bw_align_zero(w)
    i = 0
    while i < 256:
        bw_u(w, 8, 126)     # luma
        i = i + 1
    i = 0
    while i < 128:
        bw_u(w, 8, 128)     # Cb then Cr
        i = i + 1
    bw_trailing(w)
    bw_emit_nal(w, out, 3, 5)

def main() -> None:
    data: list[int] = []
    build_stream(data)

    decoder = H264Decoder()
    h264_init(decoder)
    starts: list[int] = []
    ends: list[int] = []
    count = annexb_split(data, starts, ends)
    i = 0
    while i < count:
        rc = h264_decode_nal(decoder, data, starts[i], ends[i])
        if rc < 0:
            print("error: " + decoder.err_msg)
            return
        if rc == H264_PICTURE:
            yuv: list[int] = []
            h264_frame_i420(decoder, yuv)
            rgb: list[int] = []
            h264_frame_rgb(decoder, rgb, MATRIX_BT601, 0)
            print(str(decoder.out_width) + "x" + str(decoder.out_height) + ", " + str(len(yuv)) + " bytes of I420")
            print("first pixel: " + str(rgb[0]) + " " + str(rgb[1]) + " " + str(rgb[2]))
        i = i + 1

main()
```

## Managing the decoder

| Import | Symbols | Behavior |
| --- | --- | --- |
| `h264_decoder` | `h264_init`, `h264_decode_nal`, `h264_reset`, `h264_release_frames` | Initialize scratch state, decode one NAL unit, and reset the decoder. Release disposes of picture, macroblock and NAL buffers. Reset keeps buffers for reuse. Both retain parameter sets and require an IDR before decoding resumes. |
| `h264_decoder` | `alloc_sequence`, `free_all_slots`, `compute_pic_nums`, `find_short`, `count_short`, `free_oldest_short`, `build_ref_list` | Manage the frame store and derive short-term references for a P slice. |
| `h264_decoder` | `abandon_picture`, `start_picture`, `decode_slice`, `finish_picture` | Picture and slice stages, including filtering and publishing a completed frame. |
| `h264_state` | `H264Decoder`, `Sps`, `Pps`, `SliceHdr` | The decode session, sequence parameters, picture parameters and current slice header. |
| `h264_state` | `H264_OK`, `H264_PICTURE`, `H264_ERR_*`, `UNSUP_*` | Return statuses and unsupported-feature reasons. |
| `h264_state` | `set_error`, `set_unsupported`, `unsup_name`, `fill_zeros`, `fill_value` | Record or describe decoder errors and initialize lists. |
| `h264_state` | `MAX_*`, `MB_*`, `SLOT_*`, `SPS_STRIDE`, `PPS_STRIDE` | Decoder limits, macroblock and frame slot states, packed parameter record sizes. |
