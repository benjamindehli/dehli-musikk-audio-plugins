#!/bin/bash
#
# Builds the macOS installer for one plugin.
#
#   build-pkg.sh MACHINE VERSION ARTEFACTS_DIR OUTPUT_PKG [IDENTITY]
#
# MACHINE is the plugin's name as CMakeLists gives it to dm_add_machine, such
# as Console, and ARTEFACTS_DIR is that plugin's Release folder.
#
# One component package per format, so the installer can offer them
# separately, then productbuild to wrap them in a single .pkg with a chooser.
# A plugin is a bundle, and pkgbuild wants each one alone in a staging root
# with the folder it belongs in given as the install location.
set -euo pipefail

usage="usage: build-pkg.sh MACHINE VERSION ARTEFACTS_DIR OUTPUT_PKG [IDENTITY]"
machine="${1:?$usage}"
version="${2:?$usage}"
artefacts="${3:?$usage}"
output="${4:?$usage}"

# A Developer ID Installer identity, if there is one. Without it the package
# still builds, but it cannot be notarised, and Gatekeeper refuses the
# installer on a machine that has not been told otherwise.
identity="${5:-}"

# The bundle id CMakeLists gives the plugin, com.dehlimusikk.<machine in lower
# case>, with the format added for each component package.
lower=$(echo "$machine" | tr '[:upper:]' '[:lower:]')
id="com.dehlimusikk.$lower"

here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

component() {
  local format="$1" bundle="$2" identifier="$3" location="$4"
  local src="$artefacts/$format/$bundle"

  # Both formats are always built on macOS, so a missing one is a broken
  # build, and an installer without it would ship anyway.
  if [ ! -e "$src" ]; then
    echo "no $format built at $src" >&2
    exit 1
  fi

  mkdir -p "$work/root/$format"
  cp -R "$src" "$work/root/$format/"

  # Installer relocates a bundle by default: if Spotlight finds the same
  # bundle identifier anywhere on the disk, the install goes there instead of
  # the location asked for above. On a machine that has ever built this from
  # source that means the copy in the build tree gets overwritten and nothing
  # arrives where the user was told it would. Version checking has to go the
  # same way, or a locally built copy with a higher version silently wins.
  #
  # Each root holds exactly one bundle, which is why index zero is the whole
  # story here.
  local plist="$work/$format-component.plist"
  pkgbuild --analyze --root "$work/root/$format" "$plist"
  plutil -replace 0.BundleIsRelocatable -bool NO "$plist"
  plutil -replace 0.BundleIsVersionChecked -bool NO "$plist"

  pkgbuild \
    --root "$work/root/$format" \
    --component-plist "$plist" \
    --identifier "$identifier" \
    --version "$version" \
    --install-location "$location" \
    "$work/$format.pkg"

  echo "built $format.pkg, fixed to $location"
}

component VST3 "$machine.vst3" "$id.vst3" /Library/Audio/Plug-Ins/VST3
component AU "$machine.component" "$id.au" /Library/Audio/Plug-Ins/Components

# The licence the installer shows before it will proceed.
mkdir -p "$work/resources"
cp "$here/../../LICENSE" "$work/resources/LICENSE.txt"

sed -e "s/__VERSION__/$version/g" \
    -e "s/__MACHINE__/$machine/g" \
    -e "s/__ID__/$id/g" \
    "$here/distribution.xml" > "$work/distribution.xml"

if [ -n "$identity" ]; then
  # --timestamp asks Apple's timestamp server, which can fail for a while
  # when nothing here is wrong.
  "$here/retry.sh" 4 30 productbuild \
    --distribution "$work/distribution.xml" \
    --package-path "$work" \
    --resources "$work/resources" \
    --sign "$identity" \
    --timestamp \
    "$output"

  echo "built and signed $output"
else
  productbuild \
    --distribution "$work/distribution.xml" \
    --package-path "$work" \
    --resources "$work/resources" \
    "$output"

  echo "built $output, unsigned"
fi
