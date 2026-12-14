# Bitstream reading and writing

## Reading

`br_load_bytes` loads the bytes of a NAL unit payload (after the header byte), removes emulation prevention bytes and finds the end of the RBSP. Reading past the end does not stop the program: it returns 0 and sets `reader.err`.

This program prints `165`:

```tigr
from h264_bits import BitReader, br_load_bytes, br_u

reader = BitReader()
data: list[int] = [165, 128]
br_load_bytes(reader, data, 0, len(data))
print(br_u(reader, 8))
```

| `h264_bits` | Behavior |
| --- | --- |
| `BitReader()` | Create an empty reader. `pos` tracks the bit offset, `limit` the payload length and `err` the read error flag. |
| `br_load_bytes` | Load a byte range, remove emulation prevention bytes and reset the reader to the start of the payload. |
| `br_bit`, `br_u` | Read one bit or a fixed-width unsigned value. |
| `br_ue`, `br_se`, `br_te`, `br_me` | Read unsigned, signed, truncated or mapped Exp-Golomb values. `br_me` returns -1 for an out-of-range code. |
| `br_more_data`, `br_bits_left` | Check for remaining payload and count unread bits. |
| `br_peek16`, `br_skip` | Look at the next 16 bits without consuming them, or advance the reader. |
| `br_align`, `br_byte_aligned` | Advance to, or check, the next byte boundary. |
| `annexb_split` | Append the start and end index of each NAL unit in an Annex B stream to two lists and return the count. |
| `nal_unit_type`, `nal_ref_idc`, `nal_forbidden_bit` | Extract the fields of a NAL header byte. |
| `clz16` | Count leading zero bits in a 16-bit value. |

## Writing

The writer emits syntax elements and NAL units. It does not encode pictures; [this program](decoding.md#a-complete-program-without-an-input-file) shows the elements of a minimal stream.

| `h264_bitwriter` | Behavior |
| --- | --- |
| `BitWriter`, `bw_reset`, `bw_bit_count` | Hold, clear or count the bits of an MSB-first buffer. |
| `bw_bit`, `bw_u`, `bw_ue`, `bw_se`, `bw_te` | Append one bit, a fixed-width unsigned value, or an unsigned, signed or truncated Exp-Golomb value. |
| `bw_align_zero`, `bw_trailing` | Pad with zero bits to a byte boundary, or append the RBSP stop bit and padding. |
| `bw_emit_nal` | Append the start code, NAL header and escaped payload to a list, then reset the writer. The payload must be byte aligned. |
