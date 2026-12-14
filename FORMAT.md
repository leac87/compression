# RPJA0009 and RPJA0040 containers

An experimental, version-specific format for small archives of trusted JPEGs. All multibyte integers are unsigned, little endian, except the signed residuals in a compressed registration grid. All sizes are measured in bytes. The format preserves JPEG file contents and basenames. SHA-256 detects accidental changes. Anyone can recompute an unkeyed digest.

| Offset | Length | Item |
| ---: | ---: | --- |
| 0 | 8 | ASCII RPJA0009 or RPJA0040 |
| 8 | 4 | Member count |
| 12 | variable | Consecutive member records in decode order |
| end minus 32 | 32 | SHA-256 of all preceding bytes |

Each member starts with this header.

| Offset | Length | Item |
| ---: | ---: | --- |
| 0 | 1 | UTF-8 basename length L |
| 1 | 1 | 21 for an anchor, 22 for a predicted member |
| 2 | 2 | Earlier member index, starting at zero, or 65535 for an anchor |
| 4 | 4 | Original JPEG length |
| 8 | 4 | Stored payload length P, including any side packet |
| 12 | 32 | SHA-256 of all original JPEG bytes |
| 44 | L | UTF-8 basename |
| 44 + L | P | Side packet when present, followed by the PJA-derived entropy stream |

For type 22, a four-byte byte count precedes the projector field. The projector field begins with a component mask and 64 two-byte quantizers for each flagged plane, in component order. Next come ASCII MS2, width and height in two bytes each, a one-byte grid step and a zlib stream. The grid consists of ceiling(width / step) + 1 columns and ceiling(height / step) + 1 rows. Each point has a horizontal and a vertical offset expressed in eighths of a luma pixel. Values are differenced in each axis, transformed by signed zigzag modulo 2^16 and stored as separate low and high byte groups. The [reference implementation](projector/third_party/lepton/lib/src/motion/mesh.rs) validates lengths and reconstructs the offsets. The [encoder](scripts/align.py) defines the array ordering. A full field has a limit of one million bytes.

Each restore regenerates the reference projection from the parent JPEG and the transmitted field. The parent must precede its child. A child can become a parent. In album mode, a dynamic program enumerates decoded subsets and appends the cheapest available representation of each candidate. For a fixed order, each member can choose its own least expensive eligible parent since future costs only depend on the exact reconstructed originals. Minimizing over orders therefore finds the smallest total within the generated alternatives. Ties prefer independent storage locally. The algorithm imposes no bound on the quality of an untried field.

## Entropy payload

RPJA0040 selects the experimental bias correction, including the 27-context intercept and seven shared or conditional bias updates. The parser checks the model ID explicitly. Both alternatives preserve the same member framing. The --best option compares both complete archives, prefers RPJA0009 on ties and charges no separate selection bit. The identifier is always present.

The name RPJA0009 pins model 9, the [PJA version and toolchain](scripts/pja.ps1), the [conditioning hooks](scripts/upstream.mjs), [sign hooks](scripts/adapt.mjs) and [integer parameters](src/relation.h). Encoder and decoder use one codec thread and canonical temporary names with the suffix .jpg. PJA includes the extension inside its payload. The outer index restores the original basename and letter case. The research build tests extra model IDs that have different entropy streams. Use those only with the matching experimental reader.

Read the [Rust parser](cli/container.rs), [native application](cli/main.rs) and [independent JavaScript reader](src/archive.mjs). The Rust release supports at most 100 files, 128 MiB per member, 512 MiB total raw size and 512 MiB total archive size. It rejects nonportable basenames, directory components and duplicates. Use a new output directory. Decoder resource limits are conservative for ordinary use and do not make arbitrary archives safe. Retain the release and its checksum with long-term data. There is no backward-compatibility guarantee for future versions.
