# Evaluation plan

Leandro Cota (@leac87), 13 December 2026

This is a record made during the experiments. Sampling and some baseline runs have already taken place. This is not a preregistration. The final model will be selected using only eight public development JPEGs from T01, T04, T07 and T09. Earlier public data may have informed the prior models. The personal-library results are held out from model selection. Report any deviations.

## Populations

* Native JPEGs. Screen for RGB stills, 3 to 30 million pixels, 150,000 to 134,217,728 bytes, EXIF camera model and original time, final end marker and no detected embedded motion. Deduplicate by SHA-256. Include all 608 eligible files. Group by camera model, image dimensions and EXIF orientation. Split the time-ordered lists at gaps above 120 seconds. Use the closest strictly positive adjacent time gap per event, breaking ties by sorted order. This yields 39 disjoint pairs. Retain unpaired images in the single-file study.
* Derived JPEGs. Use the primary still of single-image HEIC files with EXIF camera model and original time, 3 to 20 million pixels. Do not process video sidecars. Split at 60 seconds and take the closest positive adjacent interval of at most three seconds in each event. Rank eligible events by a deterministic SHA-256 key of their capture metadata. Use the first 200 usable pairs without repeated JPEGs. Decode the still locally to 8-bit RGB and encode JPEG at quality 92 with 4:2:0 sampling, no optimization and no progressive coding. These 400 files are a stress test for the JPEG method. There is no claim about the size, metadata or fidelity of the HEIC originals relative to these derivatives.
* The camera metadata and capture intervals cannot verify whether a person held the camera or whether a scene really matches. Do not filter by visual similarity, alignment quality or achieved savings. No library image, source path, metadata, timestamp, hash, individual record or computed map will be published.
* Public reproducibility track. Use the previously recorded Wikimedia source identities, fields and checksums. Keep pilots, prior evaluation, unrelated groups and six new-to-the-earlier-study phones separate.

## Outcomes

1. Compare actual payload bytes with PJA 0.9.16 and the prior sign model (5). Use a single PJA thread. Reopen every reported payload with a fresh decoder and check equality to all JPEG bytes. Report failures and count ties and losses. Compression of a file means restoration of that file including metadata.
2. For the first 128 native JPEGs in SHA-256 order compare lossless JPEG XL and matched sign controls. Modes 2 and 8 change the product to the first sign with the same availability mask. Mode 30 retains only the adjacent-square product over the single-sign base. Mode 31 adapts all three ADCTC contexts from Fig. 4 to this base. Mode 32 keeps the first product and uses first signs in the other slots. These are adaptations to a different coded event stream.
3. For the collection comparison try a 64-pixel registration mesh in both directions, count the transmitted map and compare the cheaper valid dependency with coding both independently. Charge identical, fixed-length neutral names in each two-member archive. A reference may be skipped. Report the reference benefit separately from single-file gains. Report aggregate byte reductions using the sum of baseline bytes as denominator. Provide paired resampling intervals, with dependence caveats.
4. The primary claims are about the measured sample, with an installed reader. No universal or speed ranking is implied. Document time and software overhead. Explicitly separate results in Lean, finite rational computation, ordinary proofs and empirical evidence.

The project was initiated by Leandro Cota with assistance from OpenAI Codex for research, implementation, formalization, experiments and writing. Original code and proofs are released under MIT. Upstream works keep their licenses.
