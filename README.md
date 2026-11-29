# Yocto 6.0 (Wrynose) setup: Poky, qemuarm64 / BeagleBone Black

Config-only repo: Yocto's own layers are fetched by `setup.sh`.

## Tested host
- Ubuntu 26.04 ARM64 in UTM on an Apple Silicon Mac
- At least 11 GiB RAM, 150 GB+ disk, locale en_US.UTF-8 (needs LOCPATH unset)

## Use
1. Install the packages from the Yocto 6.0 system requirements page.
2. `./setup.sh`
3. `source ./layers/openembedded-core/oe-init-build-env` (always run from the repo root)
4. `bitbake core-image-minimal`
5. `runqemu qemuarm64 nographic snapshot slirp`

## Notes
- `MACHINE` and `DISTRO` are set in `build/conf/local.conf`.
- This config enables an empty root password for development. Do not use it on a networked device.
