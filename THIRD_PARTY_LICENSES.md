# Third-party licenses

## Pandoc 3.6.3

- Binary: `pandoc`, distributed in `linux-x64.tar.gz`, `linux-arm64.tar.gz` and `darwin-arm64.tar.gz`.
- Copyright (C) 2006-2024 John MacFarlane and the contributors listed in the upstream notices.
- License: GNU General Public License, version 2 or later (`GPL-2.0-or-later`), with the component notices and exceptions documented in `licenses/pandoc/COPYRIGHT`.
- Project: https://pandoc.org
- Upstream release: https://github.com/jgm/pandoc/releases/tag/3.6.3
- Source code: https://github.com/jgm/pandoc/tree/3.6.3
- Source archive: https://github.com/jgm/pandoc/archive/refs/tags/3.6.3.tar.gz
- Linux upstream binary package: https://github.com/jgm/pandoc/releases/download/3.6.3/pandoc-3.6.3-linux-amd64.tar.gz
- Linux ARM64 upstream binary package: https://github.com/jgm/pandoc/releases/download/3.6.3/pandoc-3.6.3-linux-arm64.tar.gz
- macOS upstream binary package: https://github.com/jgm/pandoc/releases/download/3.6.3/pandoc-3.6.3-arm64-macOS.zip

The complete upstream copyright notices and GPL text are included in
`licenses/pandoc/COPYRIGHT` and `licenses/pandoc/COPYING.md` in each platform
archive. These notices apply to the bundled third-party software independently
of the license of the future npm installer.

Linux x64, Linux ARM64 and macOS Apple Silicon binaries are provided in this release.
Windows and macOS Intel binaries are not included.

## ExifTool 13.63

- Copyright 2003-2026, Phil Harvey.
- Distributed under the same terms as Perl: the Perl Artistic License or GPL,
  as stated in the upstream README. The upstream repository also includes a
  GPLv3 license text, retained without modification.
- Project: https://exiftool.org
- Exact source: https://github.com/exiftool/exiftool/tree/1da714924f67763b6a8a7013dd2aa1983a16f87b
- Notices: `licenses/exiftool/README`, `licenses/exiftool/LICENSE`, and
  `licenses/perl/Artistic`.
- The ExifTool application, complete module tree and runtime data (including the
  geolocation database) are included under `exiftool-runtime/`. Documentation,
  tests, examples and build scripts are omitted; retained application/module/data
  bytes are unchanged except for local SQLite file-type registration in
  `Image/ExifTool.pm`. The added `Image/ExifTool/SQLite.pm` reader and registration
  code are versioned under `scripts/` and covered by
  `licenses/sqlite-reader/NOTICE.txt` (same terms as Perl). Complete upstream
  sources and the local extension remain in the GitHub release
  asset `third-party-sources.tar.gz`. The custom `exiftool` shell launcher invokes
  the bundled Perl runtime.

## Perl 5.44.0 / relocatable-perl 5.44.0.0

- Perl copyright 1993-2026 Larry Wall and others; see `licenses/perl/README`.
- Perl license: Perl Artistic License or GPL (version 1 or later); full texts
  are in `licenses/perl/Artistic` and `licenses/perl/Copying`.
- Perl source: https://github.com/Perl/perl5/tree/v5.44.0
- Portable runtime distribution: https://github.com/skaji/relocatable-perl/releases/tag/5.44.0.0
- Relocation build scripts copyright Shoichi Kaji, licensed under the same terms
  as Perl; see `licenses/relocatable-perl/LICENSE`.
- Build scripts and patches: https://github.com/skaji/relocatable-perl/tree/5.44.0.0
- The original Perl executable and selected runtime modules, shared objects and
  Unicode data are bundled under `perl/`. The selection is defined in the source
  repository’s `scripts/perl-runtime.json`; executable and retained library bytes
  are unchanged. Development headers, static archives, POD manuals, test frameworks,
  unrelated modules, package-manager executables and `site_perl` are omitted.
  App::cpanminus and App::ChangeShebang are not redistributed.
- Runtime platform support is documented in `licenses/relocatable-perl/SUPPORT.md`.

## Archive::Zip 1.68

- Provides compressed ZIP and Office Open XML metadata support for ExifTool.
  The unmodified Perl modules are bundled under `perl/lib/5.44.0/Archive/`.
- Copyright 2000-2004 Ned Konz, 2005 Steve Peters and 2006-2012 Adam Kennedy.
  Additional module notices include Sreeji K. Das and the Info-ZIP contributors.
- License: same terms as Perl (Perl Artistic License or GPL); see
  `licenses/archive-zip/README.md`, `COPYRIGHT-NOTICES.txt`,
  `licenses/perl/Artistic` and `licenses/perl/Copying`.
- Decryption code is derived from Info-ZIP; its notices and license are retained
  in `licenses/archive-zip/COPYRIGHT-NOTICES.txt` and `INFO-ZIP-LICENSE.txt`.
  This is Archive::Zip, not an original Info-ZIP release.
- Source: https://cpan.metacpan.org/authors/id/P/PH/PHRED/Archive-Zip-1.68.tar.gz
- Complete sources are retained in the separate `third-party-sources.tar.gz`
  release asset. No source archive is installed with the binaries.
- Core `File::Copy` and `File::Find` dependencies come from the matching,
  unchanged Perl 5.44.0 distribution and retain its license terms.

## libxcrypt 4.5.2 (Linux Perl runtime)

- Statically linked into the upstream Linux Perl runtime; not included on macOS.
- License: LGPL version 2.1 or later, with additional compatible notices for
  individual source files; see `licenses/libxcrypt/COPYING.LIB` and `LICENSING`.
- Individual source-file notices are retained in
  `licenses/libxcrypt/SOURCE-NOTICES.txt` in the Linux bundles.
- Complete upstream source remains in the repository at
  `licenses/libxcrypt/libxcrypt-4.5.2.tar.xz` and in the GitHub release asset
  `third-party-sources.tar.gz`. Source archives are not installed.
- Release source download (matching the installed npm package’s vendorRelease):
  https://github.com/leandreDev/leandre-vendors-bin/releases
- The libxcrypt notices are included only in the Linux bundles.
- Source: https://github.com/besser82/libxcrypt/releases/tag/v4.5.2
- The upstream relocatable-perl build scripts linked above describe the static
  build and can be used to rebuild Perl against a modified libxcrypt.

## pdftoppm (Poppler 26.12.0)

- Files: the `pdftoppm` launcher and `pdftoppm-runtime/` (executable,
  `fonts.conf` and fonts), distributed in `linux-x64.tar.gz`,
  `linux-arm64.tar.gz` and `darwin-arm64.tar.gz`. Only this Poppler utility is
  bundled.
- Copyright 2005-2026 The Poppler Developers; copyright 1996-2011, 2022 Glyph &
  Cog, LLC (Xpdf). Contributors are listed in `licenses/poppler/AUTHORS`.
- License: GNU General Public License, version 2 (`GPL-2.0-only`); the Xpdf
  code is also available under version 3. See `licenses/poppler/COPYING`,
  `licenses/poppler/COPYING3` and `licenses/poppler/README-XPDF`.
- Project: https://poppler.freedesktop.org
- Source archive: https://poppler.freedesktop.org/poppler-26.12.0.tar.xz
- Built from unmodified sources by `scripts/build-pdftoppm.sh` in this
  repository, with the Splash renderer only. Fontconfig reads only the bundled
  `pdftoppm-runtime/fonts.conf`, which substitutes non-embedded fonts with the
  bundled fonts listed below.
- Statically linked libraries, built from unmodified sources by the same script:
  - FreeType 2.15.0, used under the GNU GPL version 2 option of its dual license;
    see `licenses/freetype/LICENSE.TXT` and `licenses/freetype/FTL.TXT`.
    Source: https://download.savannah.gnu.org/releases/freetype/freetype-2.15.0.tar.xz
  - libjpeg-turbo 3.2.1, IJG and Modified BSD licenses; this software is based
    in part on the work of the Independent JPEG Group. See
    `licenses/libjpeg-turbo/LICENSE.md` and `licenses/libjpeg-turbo/README.ijg`.
    Source: https://github.com/libjpeg-turbo/libjpeg-turbo/releases/tag/3.2.1
  - zlib 1.4, zlib license; see `licenses/zlib/LICENSE`.
    Source: https://github.com/madler/zlib/releases/tag/v1.4
  - Fontconfig 2.16.0, MIT-style license; see `licenses/fontconfig/COPYING`.
    Source: https://www.freedesktop.org/software/fontconfig/release/fontconfig-2.16.0.tar.xz
  - Expat 2.11.0, MIT license; see `licenses/expat/COPYING`.
    Source: https://github.com/libexpat/libexpat/releases/tag/R_2_11_0
- Bundled fonts, unmodified, in `pdftoppm-runtime/fonts/`:
  - Liberation Fonts 2.1.5 (Sans, Serif and Mono, 12 files), SIL Open Font
    License 1.1; see `licenses/liberation-fonts/LICENSE`.
    Source: https://github.com/liberationfonts/liberation-fonts/releases/tag/2.1.5
  - DejaVu Sans 2.37 (`DejaVuSans.ttf`, `DejaVuSans-Bold.ttf`), Bitstream Vera
    and Arev licenses, DejaVu changes in the public domain; see
    `licenses/dejavu-fonts/LICENSE`.
    Source: https://github.com/dejavu-fonts/dejavu-fonts/releases/tag/version_2_37
- Linux binaries are built in the `manylinux_2_28` image and require glibc 2.28
  or later; libstdc++ and libgcc are linked statically. The macOS binary uses
  the system C++ runtime.
- Complete sources of Poppler and the linked libraries are retained in the
  `third-party-sources.tar.gz` release asset. No source archive is installed.

Runtime notice paths above are relative to the installed package’s `bin/`
directory. Repository-only source archives are explicitly identified.
No duplicate license tree is included at the npm package root.
