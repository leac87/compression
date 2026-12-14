# Sign-model pilot

Four earlier development groups, eight public JPEGs, fixed reference fields and coding order. Each row counts the entire archive. The installed reader is excluded. Every member was unpacked in a fresh process and compared with its complete source bytes. The new variants were selected on these groups. These are development measurements.

| Group | Mode 5 | Mode 9 | Saved vs 5 | Mode 29 | Mode 28 | Mode 25 |
|---|---:|---:|---:|---:|---:|---:|
| T01 | 4,399,610 | 4,359,356 | 40,254 | 4,363,735 | 4,359,778 | 4,360,713 |
| T04 | 8,144,038 | 8,052,838 | 91,200 | 8,058,601 | 8,052,694 | 8,056,017 |
| T07 | 3,010,751 | 2,983,717 | 27,034 | 2,989,019 | 2,984,829 | 2,983,975 |
| T09 | 6,773,766 | 6,705,403 | 68,363 | 6,708,982 | 6,704,999 | 6,707,497 |
| Total | 22,328,165 | 22,101,314 | 226,851 | 22,120,337 | 22,102,300 | 22,108,202 |

Mode 9 saved 226,851 bytes over mode 5, or 1.0160% of the earlier archives. [Method and controls](SignModel.md).

| Comparison archive | Bytes in comparison minus mode 9 | Difference as % of comparison |
| --- | ---: | ---: |
| 29, both new normal differences removed | 19,023 | 0.0860% |
| 28, far normal difference removed | 986 | 0.0045% |
| 25, nonlinear tangential votes removed | 6,888 | 0.0312% |

Positive differences mean mode 9 used fewer bytes. The comparisons overlap. Each has the same framing, maps and order. They do not isolate a general mathematical property.

## Timing during concurrent laptop activity

Each T01 trial used one local worker. Other research jobs ran concurrently on the same machine. Projection and independent decoder-process launch are included, field fitting is excluded. Alternating trial order was 5 then 9, 9 then 5, and 5 then 9. The table gives milliseconds. Use a separate quiet run to estimate a speed ratio.

| Mode | Encode times | Median | Decode times | Median |
|---|---|---:|---|---:|
| 5 | 23563, 20628, 21917 | 21917 | 14694, 11181, 12071 | 12071 |
| 9 | 36546, 33815, 34480 | 34480 | 19153, 17642, 16938 | 17642 |

The mode 9 T01 archive also matched its regular SHA-256 with PJA_NOASM and PJA_NOAVX2 both set to 1. This test covers one reference-bearing pair. The [structured report](../timings/signs.json) includes binary hashes and all archive byte totals.
