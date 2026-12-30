# libc

A standard C library binding for the [Mojo](https://mojolang.org) programming
language: C standard library, POSIX, and Linux system calls exposed through
`external_call`, one sub-package per C header.

The binding surface is complete for what can be called safely and portably:
**1,601 distinct C symbols** in **1,614 calls** across **90 header-backed
sub-packages**, every call checked against the C prototype it comes from, and
every binding either exercised by a test or carrying a written reason why a
test cannot ask it (51 such reasons, 0 unexplained gaps).

- **Mojo:** `>=1.2.0,<2`
- **Platforms:** `linux-64`, `linux-aarch64`, `osx-arm64`
- **License:** MIT

## Install

Distributed as a conda package containing a precompiled `libc.mojoc`, installed
into `lib/mojo` so `import libc` works without extra flags:

```bash
pixi init -c https://conda.modular.com/max -c conda-forge -c https://prefix.dev/mojo-force .
pixi add libc
```

```mojo
from libc.math import sqrt
from libc.unistd import getpid


def main():
    print(sqrt(2.0), getpid())
```

`mojo-force` is a URL channel on [prefix.dev](https://prefix.dev), not a bare
channel name; see [Install](https://mojothon.github.io/libc/install/) for
conda/mamba, `pixi.toml` manifests, and building from source.

## What you get

```text
libc.math      libc.string     libc.stdio      libc.stdlib
libc.unistd    libc.dirent     libc.time       libc.signal
libc.pthread   libc.threads    libc.network    libc.locale
libc.sys.*     libc.constant   libc.utils      ...
```

- **C names and C answers.** Functions keep their C names and raw return
  values (`-1`/`NULL` on failure); read `errno` with
  `libc.errno.get_errno()`.
- **C layout.** Pointers are `c_ptr[T]` (`Pointer[T, MutUntrackedOrigin]`),
  defined once in `libc.constant`; structs mirror C field layout, and trivial
  ones conform to `TrivialRegisterPassable`.
- **Honest boundaries.** Calls that cannot be asked safely from a test (variadic
  arguments on arm64, privileged machine changes, writes to the process's
  standard streams or login database, non-default glibc symbol versions) stay
  bound with their reason recorded in
  [Modules](https://mojothon.github.io/libc/modules/). Calls that Mojo's type
  system cannot express, such as `long double` variants or C23 `fromfp` across
  conflicting glibc declarations, are documented as out of scope.

```mojo
from libc.string import strlen
from libc.utils import string_to_char_ptr


def main() raises:
    var text = string_to_char_ptr("hello, libc")
    print(strlen(text))
    text.unsafe_free()
```

## Verification

- CI runs the test suite on Linux x86-64, Linux aarch64, and macOS Apple
  silicon, plus lint, docs, conda packaging, and `check-checks`.
- `check-prototypes` verifies all 1,614 calls against the C headers.
- `check-tests` verifies that every binding is asked by a test or has a reason
  it cannot be; `mutation-probe` points bindings at sibling symbols to confirm
  the tests notice a wrong call.
- `check-checks` breaks the tree in 38 known ways and confirms that the check
  owning each one goes red.
- A weekly patrol installs the released package in a clean directory using the
  documented commands and calls into it.

## Documentation

The full site is at [mojothon.github.io/libc](https://mojothon.github.io/libc/):

- [Install](https://mojothon.github.io/libc/install/)
- [Usage](https://mojothon.github.io/libc/usage/)
- [Recipes](https://mojothon.github.io/libc/recipes/)
- [Modules and coverage](https://mojothon.github.io/libc/modules/)
- [What is here that C does not have](https://mojothon.github.io/libc/beyond-c/)
- [Version](https://mojothon.github.io/libc/version/)

## Development

The project uses [pixi](https://pixi.sh); `magic`/`mojoproject.toml` are gone.

```bash
pixi install              # default environment (Mojo toolchain)
pixi run test             # run the test suite
pixi run package          # build dist/libc.mojoc
pixi run format           # apply mojo format
pixi run format-check     # fail if the tree is not formatted
pixi run check-prototypes # fail if a call does not match the C prototype
pixi run check-tests      # fail if a binding no test asks, or asks on one platform only
pixi run check-release    # fail if the version is not the same everywhere it is said
pixi run check-channels   # fail if the docs name a conda channel that cannot resolve
pixi run check-warnings   # fail if the compiler cannot read a docstring as written
pixi run check-package    # fail if a name does not import through dist/libc.mojoc
pixi run check-checks     # fail if a check no longer fails on a broken tree
pixi run doc              # serve the docs locally
```

Conda packaging and docs live in their own pixi environments:

```bash
pixi run -e build build-conda   # build output/linux-64/libc-*.conda
pixi run -e build publish       # upload to prefix.dev (needs PREFIX_API_KEY)
pixi run -e docs doc-build      # build the site with mkdocs --strict
```

## Layout

```text
src/libc/           the package: one sub-package per C header
src/main.mojo       small smoke program
tests/              test suite, entry point tests/test_main.mojo
recipe/             rattler-build recipe (installs libc.mojoc)
scripts/            prototype, test, layout, mutation and release checks
scripts/publish.sh  prefix.dev upload helper
docs/               mkdocs site sources
```

## Conventions

- Pointers are spelled `c_ptr[T]` (`Pointer[T, MutUntrackedOrigin]`), defined
  once in `libc.constant`.
- C structs mirror the C field layout; trivial ones conform to
  `TrivialRegisterPassable`.
- Functions keep their C names and raw return values (`-1`/`NULL` on failure);
  read `errno` with `libc.errno.get_errno()`.

## Version

`libc.__version__` is `0.14.6`; `pixi run check-release` fails unless the
number here, `pixi.toml`, `recipe/recipe.yaml` and the two pages state the
same one. See [CHANGELOG.md](CHANGELOG.md) for the release history.
