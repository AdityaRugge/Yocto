#!/bin/bash
set -e
mkdir -p layers
git clone -b yocto-6.0 https://git.openembedded.org/bitbake layers/bitbake
git clone -b yocto-6.0 https://git.openembedded.org/openembedded-core layers/openembedded-core
git clone -b yocto-6.0 https://git.yoctoproject.org/meta-yocto layers/meta-yocto
git -C layers/openembedded-core checkout 42fa856a00ac16b2a7a83d7ecfa60a5be192b16c
git -C layers/meta-yocto checkout 904846ae078ee20de073040ebb77c86e19250f56
echo "Done. Next: source ./layers/openembedded-core/oe-init-build-env"
