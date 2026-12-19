# Skia setup

Run this command from the standalone application root or workspace root.
See the [installation guide](https://github.com/klaseca/skia-mbt#installation) for prerequisites.

```sh
moonx klaseca/skia-setup/cmd
```

| Option | Effect |
| --- | --- |
| `--target-dir DIR` | Use the same build directory as Moon. |
| `--offline` | Reuse an installation matching the current recipe and toolchain settings. Fail if none is available. |
| `--reinstall` | Restore files from the local cache without downloading or compiling. |
| `--refresh` | Fetch a fresh checkout and rebuild. Requires network access. |
| `--stage DIR` | Export the selected runtime beside the application executable. |

Use `--offline` to check for a matching installation without fetching or
building Skia. To restore the SDK already selected for the project, use
`--reinstall` even if your compiler settings have changed.

## Application scripts

```mbtx
----
import {
  "klaseca/skia-setup@0.1.0" @setup,
}
----

async fn main {
  ignore(@setup.prepare())
}
```

Use `prepare(refresh=true)` for a fresh installation and `reinstall()` for
recovery. After upgrading the bindings or setup package, run `prepare()` to
apply the current recipe. Recovery reuses the saved build for the same SDK version.

## Recover a damaged installation

> **Warning:** `moon clean` removes the Skia installation and its cached build
> from the build directory. After cleaning, run setup again to fetch and
> rebuild Skia. `--reinstall` requires the cached build.

Setup checks for required libraries on reuse. It does not scan headers or
verify installed file contents. If files under `_build/.artifacts/skia` were
changed or deleted, run the following from the same project root and pass
the same `--target-dir`, if used.

```sh
moonx klaseca/skia-setup/cmd --reinstall
```

This copies headers and libraries from the selected local build, even if
the current shell uses a different compiler. Without a project selection,
repeat the original build settings. If the build is missing or damaged, run
`moonx klaseca/skia-setup/cmd --refresh` with network access to fetch
a fresh checkout and rebuild.

`--reinstall` never downloads or compiles. It fails if the local inputs are
unavailable. Run `--stage` separately after recovery. Staging stops if
`SKIA_PATH` points to a different SDK. Unset it and rebuild before
staging, or package the external runtime yourself.

