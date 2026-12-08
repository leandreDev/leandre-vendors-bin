# Offline binary tests

ExifTool tests execute the bundled CLI against local PNG, PDF, DOCX, XLSX and
PPTX files and parse its JSON output. They verify the file type and MIME type,
plus format-specific metadata: image dimensions, PDF version and page count,
Word application and page/word counts, Excel application and worksheet count,
and PowerPoint application, slide count and presentation format. Office tests
reject extraction warnings, including missing ZIP support, rather than accepting
generic ZIP metadata.

The SQLite test uses `resources/test.db`, a real SQLite 3 database with a
`documents` table containing two rows (including Unicode text), 4096-byte pages
and `user_version = 1`. It requires successful JSON extraction, SQLite file type
and MIME type, page size/count, encoding and schema/user versions, without
extraction errors or warnings. A second real database covers 65536-byte pages
and UTF-16LE. Tests also cover content detection without a file extension,
truncated/invalid headers, and preservation of input bytes. The repository's
SQLite reader is integrated at build time into ExifTool 13.63.

Pandoc tests verify its bundled version, Markdown-to-HTML formatting and Unicode,
text extraction from the existing DOCX fixture, Markdown-to-DOCX round-trip text
preservation, and generation of a two-slide PPTX. The generated PPTX is inspected
with bundled ExifTool, and its actual slide parts and titles are checked using
the bundled Perl ZIP runtime (the reference template's slide-count metadata can
be stale). Generated files use temporary paths containing spaces and are removed
after each test. The Markdown fixture contains no remote assets.

```text
test/
├── Dockerfile
├── package.json
├── run.mjs
├── resources/
│   ├── img1.png
│   ├── pdf1.pdf
│   ├── docx1.docx
│   ├── xlsx1.xlsx
│   ├── pptx1.pptx
│   ├── test.db
│   ├── sqlite-utf16.sqlite3
│   └── pandoc.md
├── exiftool/
│   └── binaire.spec.ts
├── pandoc/
│   └── binaire.spec.ts
└── pdftoppm/
    └── binaire.spec.ts
```

Each tool gets its own directory with `binaire.spec.ts`. Shared fixture files
live in `test/resources/`. The container discovers `test/*/*.spec.ts` automatically. Use
Node's built-in test runner and assertions; no additional test framework is needed.

pdftoppm tests verify the bundled Poppler version, render only the first page of
`resources/pdf1.pdf` to a JPEG scaled to 1200 pixels wide (checking its frame
size), check that the page content is drawn in a PPM rendering, draw text set in
a non-embedded Helvetica with the bundled fonts and an empty environment, and
require a corrupted copy of the PDF to fail without producing an image.

## Local execution

Requirements: Node.js 22+ and npm on the host, plus a running Docker engine.
From the repository root, run:

```sh
npm test
```

The command performs the complete sequence:

1. Pack the current local module with `npm pack`, using its runtime files allowlist.
2. Build a Debian slim image with Node.js 24. Inside the Docker build, run
   `npm install` on that package. Its postinstall downloads and verifies the fixed
   release selected by `vendorRelease` and `scripts/bundles.json`.
3. Run the specs in a fresh container with `--network none`, using the installed
   module's `node_modules/@leandredev/leandre-vendors-bin/bin/` directory.

No manual bundle extraction, host installation or GitHub Packages registry
credentials are needed: the npm tarball comes from the local checkout. Network
access is required during image preparation for the base image and pinned GitHub
release. Docker may reuse a cached installation when the local package is unchanged.
The tests themselves cannot download tools, sources or fixtures.

The temporary Docker build context contains only the npm tarball and `test/`;
it is removed after execution, including on failure. No host credentials or
binary input directories are copied. The final image contains the installed
module and tests, without the install-stage tarball or npm cache.

Docker selects the matching Linux x64 or ARM64 bundle, including on macOS hosts.
macOS binaries are not exercised by this container. Specs use
`process.env.VENDOR_BIN_DIR` to locate executables. Copy fixtures to a temporary
directory before testing operations that modify files.

## GitHub Actions

The manual **Offline binary tests** workflow calls the same `npm test` command
on Linux x64, including installation inside Docker and the offline test run.
ARM64 and macOS CI coverage remain to be added.
