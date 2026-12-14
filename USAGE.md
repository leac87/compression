# RPJA 0.9.1 for Windows x64

This is a research archiver for preserving **all original JPEG bytes**, including metadata. It is intended for trusted local images and trusted archives. Use it on copies and keep every original. Retain this reader with the archives. It is unsigned experimental software and the format is version-specific.

## Quick start

Extract the entire ZIP into a new directory. Open PowerShell in that directory. No runtime installation, network connection or model download is needed to pack, verify or restore independent JPEGs.

```powershell
.\rpja.exe pack photos.rpa first.jpg second.jpg
.\rpja.exe list photos.rpa
.\rpja.exe verify photos.rpa
.\rpja.exe unpack photos.rpa restored
```

Paths may be quoted and contain spaces. All output files and extraction directories must be new. The input files keep their basenames. Choose unique JPEG names, ignoring case, up to 230 UTF-8 bytes. Paths, file dates, alternate data streams and permissions are outside the archive. The client stores and restores the contents of the files themselves.

The independent command accepts 1 to 100 JPEGs. A member can be at most 128 MiB. Total raw data and total archive size are each capped at 512 MiB. Allow extra free disk space in your temporary directory. Keep private inputs and temporary files on a trusted machine. A crash can leave temporary copies. There is no encryption. The outer digest detects accidental corruption and cannot authenticate the sender.

## Choosing the sign model

The default is the locked research model 9. Add **--best** before the packing command to encode and verify two complete archives and save the smaller one. This takes extra time. It can be useful for JPEG files from a camera that consistently favors one sign over the other. Forcing **--bias** uses model 40 alone. It may be worse on other images. Decoding selects the required model automatically.

```powershell
.\rpja.exe --best pack selected.rpa first.jpg second.jpg
.\rpja.exe verify selected.rpa
```

The same options work before album or search. The program chooses one entropy model for the entire archive. Select a new output path each time.

## Related photographs

For 2 to 6 JPEGs, the optional album commands also test directions of prediction. Equal image dimensions and sampling are required for a reference. The program keeps independent encodings when they are shorter or a candidate fails. It always pays for transmitted registration data. All selected references are internal to the archive.

One-time setup with PowerShell 7 downloads the checksum-pinned portable Python, NumPy and OpenCV needed only for registration. With those packages already available, set the RPJA_PYTHON environment variable to the absolute path of a compatible Python executable and skip setup.

```powershell
./scripts/vision.ps1
.\rpja.exe album pair.rpa first.jpg second.jpg
.\rpja.exe verify pair.rpa
.\rpja.exe unpack pair.rpa restored-pair
```

The album command tries a 64-pixel grid. The optional search command tries 40- and 64-pixel grids and a coarser global fit. It can take several minutes. The number of ordered comparisons grows as the number of inputs times one less than that number. The decoder does not require Python or internet access.

## Verification

Packing launches fresh decoder processes and compares the entire decoded contents against the inputs before writing the archive. The verify command repeats decoding and checks each stored length and SHA-256 digest. List only reads the checksummed index. A write interrupted by storage failure can leave a partial output. If any command fails, keep the originals and choose new output paths for a retry.

For an optional test with Python 3.10 or newer, run the following command. It uses two synthetic test files in a temporary directory.

```powershell
python tests/smoke.py
```

The reader accepts the RPJA0009 and RPJA0040 research formats. Stock JPEG tools cannot view the compressed archive directly. Restore the JPEGs before opening them in a photo application. There is no HEIC, video, motion-photo or general-purpose file encoder. Photographs that are unsupported by the underlying codec may fail. Compression ratios depend on the files and some outputs may grow.

Project and source code are at [github.com/leac87/compression](https://github.com/leac87/compression). The initiator is Leandro Cota. OpenAI Codex assisted in the research and development. Contributions are available under MIT with [third-party terms](THIRD_PARTY.md).
