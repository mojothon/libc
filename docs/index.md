# libc

`libc` is a binding layer that exposes the C standard library, POSIX and Linux
system calls to [Mojo](https://mojolang.org) through `external_call`.

Every header gets its own sub-package, so you import only what you need:

```text
libc.math      libc.string     libc.stdio      libc.stdlib
libc.unistd    libc.dirent     libc.time       libc.signal
libc.pthread   libc.network    libc.sys.*      ...
```

## Status

The package targets **Mojo `>=1.2.0,<2`** (`libc.__version__` is `0.14.6`) and
is published to the `mojo-force` channel on [prefix.dev](https://prefix.dev).
CI exercises the full test suite on Linux x86-64, Linux aarch64, and macOS
Apple silicon, alongside prototype, test, layout, mutation and release checks.

The binding surface is complete for what can be called safely and portably:
**1,601 distinct C symbols** in **1,614 calls** across **90 header-backed
sub-packages**. Every call is checked against the C prototype it comes from,
and every binding is either exercised by a test or carries a written reason why
a test cannot ask it. See [Modules](modules.md) for the per-header inventory,
the 51 unasked calls and their reasons, and the calls each platform asks alone;
see [Beyond C](beyond-c.md) for what is here that C does not have.

## Quick start

```mojo
from libc.math import sqrt
from libc.string import strlen
from libc.utils import string_to_char_ptr


def main() raises:
    print(sqrt(2.0))

    var ptr = string_to_char_ptr("hello")
    print(strlen(ptr))
    ptr.unsafe_free()
```

Memory and environment come from `libc.stdlib`:

```mojo
from libc.stdlib import atoi, free, malloc
from libc.utils import string_to_char_ptr


def main():
    var block = malloc(8)
    block.unsafe_store(0, 65)
    _ = free(block)

    var digits = string_to_char_ptr("512")
    print(atoi(digits))
    digits.unsafe_free()
```

See [Install](install.md) and [Usage](usage.md) for the details.

## License

MIT. See [LICENSE](https://github.com/mojothon/libc/blob/main/LICENSE).
