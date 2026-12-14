# Stream inspection and parameter sets

## Inspect a stream

`h264_scan_stream` reads an Annex B stream without decoding pictures: NAL unit counts, SPS and PPS fields, slice types and whether the stream is inside the [supported subset](supported-streams.md). Use a new `StreamInfo` for each scan. With a non-zero `verbose` argument it also prints the first SPS and PPS.

This program writes one SPS and inspects it. The last line it prints is `640x480`.

```tigr
from h264_bitwriter import BitWriter, bw_u, bw_ue, bw_bit, bw_trailing, bw_emit_nal
from h264_info import StreamInfo, h264_scan_stream, h264_print_info

w = BitWriter()
data: list[int] = []
bw_u(w, 8, 77)          # profile_idc: Main
bw_u(w, 8, 0)           # constraint flags
bw_u(w, 8, 30)          # level_idc
bw_ue(w, 0)             # seq_parameter_set_id
bw_ue(w, 0)             # log2_max_frame_num_minus4
bw_ue(w, 2)             # pic_order_cnt_type
bw_ue(w, 1)             # max_num_ref_frames
bw_bit(w, 0)            # gaps_in_frame_num_value_allowed_flag
bw_ue(w, 39)            # pic_width_in_mbs_minus1
bw_ue(w, 29)            # pic_height_in_map_units_minus1
bw_bit(w, 1)            # frame_mbs_only_flag
bw_bit(w, 1)            # direct_8x8_inference_flag
bw_bit(w, 0)            # frame_cropping_flag
bw_bit(w, 0)            # vui_parameters_present_flag
bw_trailing(w)
bw_emit_nal(w, data, 3, 7)

info = StreamInfo()
h264_scan_stream(data, info, 0)
h264_print_info(info)
print(str(info.width) + "x" + str(info.height))
```

The verdict covers what parameter sets and slice types reveal. Problems inside slice data only appear when [decoding](decoding.md).

## Symbols

| Import | Symbols | Behavior |
| --- | --- | --- |
| `h264_info` | `StreamInfo`, `h264_scan_stream`, `h264_print_info`, `profile_name` | Store inspection results, scan an Annex B stream, print its summary, or convert a profile number and constraint flags to a profile name. |
| `h264_params` | `parse_sps`, `parse_pps`, `parse_slice_header` | Fill sequence parameters, picture parameters or the current slice header from a bitstream. `parse_sps` and `parse_pps` take a [reader](bitstream.md#reading) positioned after the NAL header, return 0 or `H264_ERR_BITSTREAM`, and record unsupported features in `unsup`. `parse_slice_header` works on a decoder. |
| `h264_params` | `sps_width`, `sps_height`, `sps_store`, `sps_load`, `pps_store`, `pps_load` | Calculate cropped dimensions, or move parameter records to and from the decoder's packed tables. |
| `h264_params` | `profile_has_chroma_info`, `skip_scaling_list` | Check whether a profile has the extra chroma syntax, or advance past a scaling list. |
