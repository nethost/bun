# Bun Container

Each supported Bun minor version has its own build directory and tags. Patch tags such as `1.5.0` are not built.

| Directory | Bun | Runtime tags | Development tag |
| --- | --- | --- | --- |
| `debian-1.5` | 1.5.0 | `1.5`, `1.5-base` | `1.5-slim` |
| `debian-1.4` | 1.4.5 | `1.4`, `1.4-base` | `1.4-slim` |

The runtime tags of one version name the same Linux amd64 and arm64 image. It runs Bun on `nethost/debian:13-base`, which supplies the glibc runtime Bun needs. The base follows Google's Distroless `base-nossl` approach and keeps Tini as PID 1.

The `-slim` tag is the Linux amd64 and arm64 development image. It runs Bun on `nethost/debian:13-slim` with the Debian build toolchain, Bash and APT.

Both images run as `root` (UID 0). Global package executables install into `/usr/local/bin`.

The `-base` runtime inherits Tini as its entrypoint and contains no shell. The `-slim` development image starts Tini before the shell entrypoint in `/home/bun/app`. Both include `bunx` and a `node` fallback that runs Bun.

```sh
docker run --rm nethost/bun:1.5 /usr/local/bin/bun --version
docker run --rm nethost/bun:1.5 /usr/local/bin/bun -e 'console.log(Bun.version)'
docker run --rm -it -v "$PWD:/home/bun/app" -w /home/bun/app nethost/bun:1.5-slim bash
```

## Build

Run `./debian-1.5/build.sh` or `./debian-1.4/build.sh` to build both images of that version for amd64 and arm64. Use `--print` to inspect the targets and version tags. Publishing to the configured registries requires an explicit `--push`.

For a patch update, change the Bun version in the Dockerfile and Bake file together and update the official Bun index digest. The build checks the installed executable against the requested version.

To check a locally loaded image, run the smoke test from the repository root with the expected Bun version. For arm64 use `arm64` as the expected JavaScript architecture.

```sh
docker run --rm -i --platform linux/amd64 nethost/bun:1.5-slim /bin/sh -s -- 1.5.0 x64 < tests/smoke.sh
```
