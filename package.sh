#!/bin/sh
# sh package.sh <version>: builds the add-in (docker, arm64) and makes the zip for the OpenMPC catalog in dist/.
# MPC_VST = a checkout of open-mpc/mpc-vst-plugins.
set -e
cd "$(dirname "$0")"
V=${1:?version}; : "${MPC_VST:?a checkout of open-mpc/mpc-vst-plugins}"
grep -q "^ADDIN_VERSION=$V\$" addin.manifest || { echo "error: addin.manifest has another version than $V" >&2; exit 1; }
make aarch64
rm -rf dist package; mkdir package
cp addin.manifest build-aarch64/live-output-recorder.so LICENSE package/
python3 "$MPC_VST/tools/release_addin.py" --dir package --version "$V" --repo JoeKays/mpc-live-output-recorder --license MIT -o dist \
    --about "Shift + Rec to Arrange records the outputs live, one FLAC file for every pair that plays." \
    --requires "An MPC with 64-bit software (Gen2); tested on the MPC Live III with MPC OS 3.11"
python3 "$MPC_VST/tools/catalog_check.py" dist/*.zip --catalog --expect-id live-output-recorder --expect-repo JoeKays/mpc-live-output-recorder
