# Codec building blocks

The routines the [decoder](decoding.md) is made of. Most of them work on an initialized `H264Decoder` in the middle of a picture, or on flat sample lists with offsets and strides. Parameter types are in the [signature index](developers/signatures.md). These names are not part of the `h264` main import.

| Import | Symbols | Behavior |
| --- | --- | --- |
| `h264_cavlc` | `bit_length`, `vlc_build`, `vlc_get`, `cavlc_init`, `cavlc_residual` | Measure an integer's bit width, build and query variable-length decode tables, and parse residual coefficients. |
| `h264_deblock` | `bs_inner`, `clip51`, `db_tc0`, `db_luma`, `db_chroma`, `deblock_mb`, `deblock_picture` | Compute boundary strength and clipping thresholds, or apply the loop filter to planes, macroblocks or a picture. |
| `h264_inter` | `median3`, `mv_predict`, `mv_predict_skip`, `mv_store` | Calculate or record partition motion vectors. |
| `h264_inter` | `mc_copy`, `mc_copy_within`, `mc_fetch_patch`, `mc_put`, `mc_put_avg`, `mc_filt_h`, `mc_filt_v`, `mc_filt_hv`, `mc_luma`, `mc_chroma_plane`, `mc_partition` | Copy, interpolate or combine reference samples for motion compensation. |
| `h264_mb` | `mb_begin`, `neighbour_i4_mode`, `luma_nc`, `chroma_nc`, `chroma_qp`, `read_qp_delta`, `read_ref_idx`, `inter_part` | Prepare macroblock state and resolve neighbors, quantization, reference indices and partition data. |
| `h264_mb` | `parse_residual`, `add_luma_block`, `add_luma_residual`, `add_chroma_residual` | Parse residual coefficients and apply them to predicted samples. |
| `h264_mb` | `decode_intra_mb`, `decode_inter_mb`, `decode_ipcm`, `decode_skip_mb`, `decode_mb`, `decode_slice_data` | Decode each macroblock mode, or all macroblocks of a slice. |
| `h264_recon` | `I4_*`, `clip255`, `idct4x4_add`, `idct_dc_add`, `luma_dc_transform`, `chroma_dc_transform`, `chroma_dc_block`, `pred4x4`, `pred16x16`, `pred_chroma8x8` | Intra prediction modes, sample clipping, inverse transforms and predicted blocks. |
| `h264_tables` | `BLK_*`, `CBP_*`, `CHROMA_QP`, `CLZ4`, `CT*`, `DB_*`, `NORM_ADJUST`, `POS_CLASS`, `RUN_*`, `TZ*`, `ZIGZAG4` | Block positions, coded block patterns, quantizers, VLC codes, filter thresholds and coefficient scan order. |
