# Reproducing the library protocol locally

[The plan](PLAN.md) records the sampling and comparisons. **Use a separate local directory that you will never commit.** The scripts write a private working set, which includes paths, camera metadata, derived photographs, projections, hashes and compressed payloads. Do not put that working set in a public checkout. Keep the originals. These scripts never modify input photographs.

The Windows reference environment used CPython 3.12, Pillow 13.0.0, pillow-heif 1.9.0 and NumPy 2.3.5. Registration used a different, pinned Python 3.12.10 with OpenCV 4.12.0 and NumPy 2.2.6 installed by the vision script. Keep that environment separate. Use the Windows research tools, including the stock PJA binary, plus the official JPEG XL 0.13.0 x64 Windows static tools. The two JPEG XL executables must live together. The study uses lossless JPEG reconstruction, effort 9 and one codec thread. Hardware, total active jobs and concurrent testing varied during the rate study. Treat its timers as diagnostics.

## Protocol

From a new private directory, set the repository and camera paths in PowerShell. The reference counts depend on one private library. The commands below show how to repeat the measurement on your own files. They will generate a sizable cache of private data. Do not use the root of a drive as the library path.

```powershell
$repo = 'C:\path\to\compression'
$photos = 'D:\path\to\local\stills'
$lab = "$repo/study"
$python = "$repo/tools/py/python.exe"
$env:CJXL = 'C:\path\to\cjxl.exe'
python "$lab/indexphotos.py" $photos list.jsonl
python "$lab/cohort.py" native "$repo/results/sources.json" native
python "$lab/heif.py" $photos heif.jsonl
python "$lab/cohort.py" derived derived
python "$lab/fitmaps.py" $repo $python
foreach ($family in 'native','derived'){
  python "$lab/benchmark.py" $family pja,5,9 solo 2 $repo $python
  python "$lab/benchmark.py" $family 0,9 both 2 $repo $python
  python "$lab/archive_audit.py" $family $repo 2
}
python "$lab/benchmark.py" native jxl,2,8,29,30,31,32,34,35,36,37 subset 2 $repo $python 128
python "$lab/report.py" --write
```

This first report emits aggregate results for completed comparisons. Review all data before sharing. A different library may include unsupported photos. Inspect local errors before interpreting the results. The study never substitutes an estimate for a failed trial. The HEIC scripts only operate on the still image. A live asset's separate video file is ignored. Neither HEIC sizes nor fidelity relative to HEIC are outcomes.

The extra modes 36 and 37 are exploratory. They were suggested by the ADCTC control on this same 128-file subset and had no role in selecting M9. They are candidates in the separate follow-up below. Mode 29 evaluates boundary differences on that subset.

## Follow-up and coefficient audit

[The follow-up](FOLLOWUP.md) specifies selection and confirmation. Use the same private directory and the experimental binaries. The comparison below requires a sufficient number of independent candidates. The final reference study has 608 native files. The selected variant is M40. The pilot consists of the first 32 native entries. Files 33 to 128 contribute to neither the new choice nor its confirmation. Only the 480 remaining files enter the new confirmation contrast.

```powershell
python "$lab/benchmark.py" native 38,39,40 subset 2 $repo $python 32
$choice = python "$lab/secondary.py" --id
python "$lab/benchmark.py" native $choice confirmation 2 $repo $python
python "$lab/sign_balance.py" $repo > balance.json
python "$lab/independent_signs.py" "$repo/public-photos" > independentsigns.json
python "$lab/auxiliary.py" "$repo/public-photos" > auxiliary.json
python "$lab/reconcile.py" > signs.json
python "$lab/report.py" --final --write
```

The final flag requires completed study comparisons, including the secondary confirmation, and zero failed attempts. The independent and auxiliary sign-count scripts use jpeglib 1.0.2 with libjpeg 6b and NumPy. The independent script reads the primary luma array. The auxiliary script uses stock PJA only to locate embedded JPEGs, deduplicates them within each file, then reads their luma arrays via libjpeg. Only the aggregate counts enter the paper. The secondary selection and the balance analysis have no role in fitting or evaluating the primary model.

The [archive audit](audit.json) counts the 239 selected M9 archives. We reran each in both the 0.9.0 and 0.9.1 Windows readers. Each reader independently restored all 478 JPEG files and reported matching totals. To repeat with two extracted readers, supply their respective paths as the second argument to archive_audit.py. Only the 0.9.1 client supports M40.

## Client search check

We also ran the packaged version 0.9.1 client on the 39 native pairs. This separate engineering check reuses the same pairs, including some inputs previously used in model selection. It runs --best search with both models and all three registration settings, then unpacks in a fresh process. Run it from the private directory, after M9 benchmarking, with the same portable vision setup. This can take a long time. It creates a private resumption cache in search-private. Use a fresh cache for any changed inputs or software.

```powershell
$env:RPJA_PYTHON = $python
python "$lab/search.py" $repo 2 > search.json
```

The comparison charges all bytes in the chosen archive. A step of zero means independent storage. Steps 40 and 64 use local refinement. The 96-pixel setting samples the global fit. Timings in the paper cover independent files and exclude this additional search.

## Definitions

* A member in an independent result is the codec payload. For two-member archives, each filename is a five-byte neutral alias. The common index, descriptors, names and trailing digest cost 142 bytes. A dependency pays the complete compressed field, its four-byte length and the residual payload. A single independently framed member costs 93 bytes beyond the payload for this naming convention.
* The reference comparison for model 9 takes the shortest of the independent pair and the two valid directed candidates. Ties prefer independence, then forward capture order. The older policy uses original PJA for the independent candidates and the earlier conditional model 0 for the reference candidates. Both policies pay exactly the same field costs and outer framing. The client reads both RPJA0009 (primary) and RPJA0040 (secondary). The model 0 comparison is an accounting of measured streams under the same framing convention.
* Each point estimate is 100 times the difference in total bytes divided by the total baseline bytes. Quantiles refer to individual reductions. Wins count strictly shorter outputs. Pair entries named **same** include identical framing on both sides. **same_bare** gives the independent baseline its payloads without any framing. **force** forces a later photo to use the earlier one even when that hurts. **one_way** compares optional forward prediction with the full two-direction selection. **counterfactual** compares independent storage with that optional forward policy.
* Each interval draws the observed number of capture days with replacement 10,000 times. Each draw retains all associated rows. A pair belongs to the day of its earlier image. The computation uses a NumPy PCG64 generator seeded with 20261213 and the 2.5 and 97.5 percentiles of the ratio statistic. This resampling characterizes variation across days in one convenience library. It cannot model uncertainty across photographers, devices, years, or application domains.

Use the public study in [the repository](../README.md) to verify actual inputs and archive hashes without personal files.
