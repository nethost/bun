# Bun Container

The tags `1.4`, `1.4.5`, and `1.4-slim` point to the same Linux amd64 and arm64 image. It runs the official Bun 1.4.5 binary on `nethost/debian:13-slim` and includes the Debian build toolchain and system CA certificates. Use `1.4-slim` for development and native dependency builds.

The default user is `root` (UID 0). Global package executables install into `/usr/local/bin`.

Tini starts the entrypoint in `/home/bun/app`. Pass a script or Bun flags directly, or specify an executable such as `sh`. The image includes `bunx` and a `node` fallback that runs Bun.

```sh
docker run --rm nethost/bun:1.4 --version
docker run --rm nethost/bun:1.4 -e 'console.log(Bun.version)'
docker run --rm -it -v "$PWD:/home/bun/app" -w /home/bun/app nethost/bun:1.4-slim bash
```

## Build

Run `./debian-1.4/build.sh` to build the image for amd64 and arm64. Use `--print` to inspect the platforms and version tags. Publishing to the configured registries requires an explicit `--push`.

For a patch update, change the Bun version in the Dockerfile and Bake file together and update the official Bun index digest. The build checks the installed executable against the requested version.

To check a locally loaded image, run the smoke test from the repository root. For arm64 use `arm64` as the expected JavaScript architecture.

```sh
docker run --rm -i --platform linux/amd64 nethost/bun:1.4.5 sh -s -- 1.4.5 x64 < tests/smoke.sh
```
