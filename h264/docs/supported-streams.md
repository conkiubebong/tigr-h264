# Supported streams and errors

## What the decoder accepts

- Annex B NAL units, 8-bit 4:2:0, progressive frames.
- CAVLC entropy coding.
- I and P slices, several slices per picture in raster order.
- Intra 4x4, Intra 16x16 and I_PCM macroblocks; inter partitions from 16x16 down to 4x4; P_Skip.
- Several short-term reference frames, reference list modification, sliding window, memory management operations 1 and 5.
- The in-loop deblocking filter and frame cropping.

## What it refuses

A refused stream returns `-H264_ERR_UNSUPPORTED`. `decoder.unsup` holds the reason and `unsup_name` turns it into text.

| Reason | Feature |
| --- | --- |
| `UNSUP_CABAC` | CABAC entropy coding |
| `UNSUP_INTERLACE` | field pictures and MBAFF |
| `UNSUP_B_SLICE` | B slices |
| `UNSUP_SP_SI` | SP and SI slices |
| `UNSUP_TRANSFORM_8X8` | 8x8 transform |
| `UNSUP_SCALING_MATRIX` | scaling matrices |
| `UNSUP_CHROMA_FORMAT` | chroma format other than 4:2:0 |
| `UNSUP_BIT_DEPTH` | bit depth other than 8 |
| `UNSUP_LOSSLESS` | lossless transform bypass |
| `UNSUP_WEIGHTED_PRED` | weighted prediction in a P slice |
| `UNSUP_FMO` | more than one slice group |
| `UNSUP_ASO` | arbitrary slice order or repeated macroblocks |
| `UNSUP_DATA_PARTITIONING` | NAL unit types 2 to 4 |
| `UNSUP_LONG_TERM` | long-term reference pictures |
| `UNSUP_FRAME_GAP` | gap in `frame_num` when the SPS allows gaps |
| `UNSUP_PIC_SIZE` | above the size limits below |

The decoder accepts progressive UHD 3840×2160 and DCI 4096×2160 when the
stream uses the features listed above. The coded dimensions may be at most
256 macroblocks per side and `MAX_FRAME_MBS` (36,864) per picture. The
reference count is limited to 16 and to `MAX_DPB_MBS` (184,320) divided by
the number of macroblocks per picture. These are allocation limits. At UHD,
up to five short-term references fit in the decoded picture buffer, with
one additional slot for the picture being decoded.

Slices marked redundant (`redundant_pic_cnt` above 0) are ignored. SEI, access unit delimiters and other NAL types the decoder does not need are skipped.

## Errors

| Code | Meaning |
| --- | --- |
| `H264_ERR_BITSTREAM` | malformed or truncated data |
| `H264_ERR_UNSUPPORTED` | feature outside the supported subset |
| `H264_ERR_MISSING_PS` | a slice refers to an SPS or PPS that was not received |
| `H264_ERR_MISSING_REF` | a reference picture is missing, or the decoder is waiting for an IDR |
| `H264_ERR_INCOMPLETE` | a picture ended with macroblocks missing |

`decoder.err` keeps the code and `decoder.err_msg` a description. This program feeds a slice without parameter sets and prints `-3` followed by the message:

```tigr
from h264_state import H264Decoder
from h264_decoder import h264_init, h264_decode_nal

decoder = H264Decoder()
h264_init(decoder)
nal: list[int] = [101, 136, 192]
print(h264_decode_nal(decoder, nal, 0, len(nal)))
print(decoder.err_msg)
```

## Troubleshooting

- **Every picture after an error returns `H264_ERR_MISSING_REF`.** A picture that hits an error is dropped and everything up to the next IDR picture is refused. Keep feeding NAL units until an IDR arrives.
- **Decoding starts in the middle of a stream.** A new decoder waits for an IDR picture.
- **You do not know why a stream is refused.** Run [stream inspection](inspection.md) on it; it prints a verdict.
