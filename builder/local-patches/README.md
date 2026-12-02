# Local build-environment patches

`zimaos-network-workarounds.patch` records the **environment-specific** changes that were
applied (on top of this tree) on the build host used to produce the shipped binary
(ZimaOS, access to GitHub / crates.io / crosstool-NG mirrors only through a local proxy).

They only change *where* things are downloaded from and a few host-compatibility details.
They do **not** change what is compiled (source versions/commits, configure flags, patches).

What it contains:

- `builder/makeimage.sh`: pins the BuildKit builder's proxy to `127.0.0.1:18097` (an SSH
  reverse tunnel to the operator's proxy).
- `builder/images/base/Dockerfile`: rustup/cargo through the USTC mirror.
- `builder/images/base-linux64/Dockerfile`: crosstool-NG from a pre-downloaded tarball and
  pre-fetched toolchain source tarballs (`ctng-tarballs/`), proxy env for `ct-ng`.
- `builder/images/base/git-mini-clone.github.sh`: git-mini-clone variant that downloads
  GitHub archive tarballs instead of `git fetch` (flaky through the proxy).
- `builder/generate.sh`: `chmod +x` for helper scripts and refresh of the helper above.
- `builder/scripts.d/25-openssl.sh`: tolerate a missing optional submodule.
- `builder/scripts.d/50-amf.sh`: use a pre-downloaded AMF archive when present.

On a host with normal network access none of this is needed; use the tree as committed.

Apply (only if you need it): `git apply builder/local-patches/zimaos-network-workarounds.patch`
(the Dockerfile for `base-linux64` additionally expects `crosstool-ng-185f348.tar.gz` and
`ctng-tarballs/` next to it).

## Host requirements notes

`builder/build.sh` runs on the host (not in the container) and needs: `docker`, `rsync`,
`xargs`, `dpkg-parsechangelog`, `stat`, `mktemp`. ZimaOS lacks `xargs` and
`dpkg-parsechangelog`; small stand-ins were placed on `PATH` for the shipped build:

- `xargs` with no arguments: split stdin like the shell and print the words joined by one space.
- `dpkg-parsechangelog --show-field Version -l <file>`: print the version from the first line of
  `debian/changelog`.
