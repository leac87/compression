# Data safety

RPJA is experimental. Keep originals, backup copies and the matching decoder. Check the hash of a download against a trusted copy of the release manifest. The project does not sign its Windows executables. Only open trusted JPEGs and archives. The code calls native decoders, uses temporary disk storage and has no hostile-input safety certification.

An archive preserves metadata including locations if present. An unkeyed SHA-256 digest checks integrity and cannot authenticate the sender. Temporary files are removed on a normal exit. A crash or power failure may leave copies in the temporary directory. The client handles file contents and safe basenames only, without preserving directory structure, permissions or filesystem timestamps. No encryption or secure deletion is provided.

For an unexpected verification failure, keep the source JPEG separate from the archive and stop using the affected build for storage. Report the version and a synthetic reproducer if available. Do not post personal media or sensitive diagnostic logs. For sensitive reports use the repository's private reporting channel if enabled, or ask the maintainer for a private contact method without posting the details.
