# PCRE2

Stripper uses the 8-bit regular expression library. Its [build script](../../metamod/stripper/scripts/build.py) compiles the C sources in `src/` for x86 and links them into the parser. There is no standalone runtime file. The build enables Unicode support and leaves the optional JIT disabled.

## Credits and source code

- **Authors** · Philip Hazel, Zoltan Herczeg, the University of Cambridge and the [PCRE2 contributors](licenses/AUTHORS.md).
- **Source code** · [PCRE2 10.47 as bundled by AlliedModders](https://github.com/alliedmodders/stripper-source/tree/00a4e0232189e764954b31adfbbfab9649b8ca3a/pcre). The local subset follows the upstream PCRE2_SOURCES list. The generic headers and default character table are stored as `config.h`, `pcre2.h` and `pcre2_chartables.c`. Prebuilt libraries, utilities, optional JIT dependencies and tests are excluded.

## Licenses and notices

Keep the original [PCRE2 license and exception](LICENSE), authorship file and individual source headers with the component.

[Metadata](metadata.json)
