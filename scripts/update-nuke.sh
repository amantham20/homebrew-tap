#!/usr/bin/env bash
# Regenerate Formula/nuke.rb for a nuke release.
#
# Usage: update-nuke.sh <version> <checksums.txt> [formula]
#
# <version> is the release tag, with or without the leading v. Works offline
# and changes nothing unless the release is 2.0.0 or later, newer than the
# formula, and has a checksum for all four binaries.

set -euo pipefail

die()
{
  echo "Error: $*" >&2
  exit 1
}

[[ $# -eq 2 || $# -eq 3 ]] || die "usage: $0 <version> <checksums.txt> [formula]"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="${ROOT}/scripts/nuke.rb.template"
VERSION="${1#v}"
CHECKSUMS="$2"
FORMULA="${3:-${ROOT}/Formula/nuke.rb}"

NUMBER='(0|[1-9][0-9]{0,8})'
SEMVER="^${NUMBER}\\.${NUMBER}\\.${NUMBER}\$"

# newer A B: whether version A is greater than version B
newer()
{
  local i a b
  IFS=. read -ra a <<<"$1"
  IFS=. read -ra b <<<"$2"
  for i in 0 1 2
  do
    if ((a[i] != b[i]))
    then
      ((a[i] > b[i]))
      return
    fi
  done
  return 1
}

[[ "${VERSION}" =~ ${SEMVER} ]] || die "not a release version: $1"
if newer 2.0.0 "${VERSION}"
then
  echo "Nothing to do: ${VERSION} is a 1.x release, from before the rewrite"
  exit 0
fi

[[ -r "${CHECKSUMS}" ]] || die "cannot read ${CHECKSUMS}"
# The checksum of one release file, which has to be listed exactly once.
checksum()
{
  local sum
  sum="$(awk -v name="$1" '{ sub(/\r$/, "") } $2 == name || $2 == "*" name { print $1 }' "${CHECKSUMS}")"
  [[ "${sum}" =~ ^[0-9a-f]{64}$ ]] || die "no single valid sha256 for $1 in ${CHECKSUMS}"
  echo "${sum}"
}
DARWIN_ARM64="$(checksum nuke-darwin-arm64)"
DARWIN_AMD64="$(checksum nuke-darwin-amd64)"
LINUX_ARM64="$(checksum nuke-linux-arm64)"
LINUX_AMD64="$(checksum nuke-linux-amd64)"

# Empty while the formula is head-only.
CURRENT=""
if [[ -e "${FORMULA}" ]]
then
  CURRENT="$(sed -n 's|^ *url ".*/releases/download/v\([^/]*\)/.*|\1|p' "${FORMULA}" | sort -u)"
  [[ -z "${CURRENT}" || "${CURRENT}" =~ ${SEMVER} ]] || die "cannot make out the version in ${FORMULA}"
fi
if [[ "${CURRENT}" == "${VERSION}" ]]
then
  for sum in "${DARWIN_ARM64}" "${DARWIN_AMD64}" "${LINUX_ARM64}" "${LINUX_AMD64}"
  do
    grep -q "sha256 \"${sum}\"" "${FORMULA}" ||
      die "the files of release ${VERSION} have changed since the formula was made; release a new version instead"
  done
  echo "Nothing to do: the formula is at ${CURRENT}"
  exit 0
fi
if [[ -n "${CURRENT}" ]] && newer "${CURRENT}" "${VERSION}"
then
  echo "Nothing to do: the formula is at ${CURRENT}, newer than ${VERSION}"
  exit 0
fi

NEW="$(sed -e "s/@VERSION@/${VERSION}/g" \
  -e "s/@SHA256_DARWIN_ARM64@/${DARWIN_ARM64}/" \
  -e "s/@SHA256_DARWIN_AMD64@/${DARWIN_AMD64}/" \
  -e "s/@SHA256_LINUX_ARM64@/${LINUX_ARM64}/" \
  -e "s/@SHA256_LINUX_AMD64@/${LINUX_AMD64}/" \
  "${TEMPLATE}")"
printf '%s\n' "${NEW}" >"${FORMULA}"
echo "Updated ${FORMULA} from ${CURRENT:-head-only} to ${VERSION}"
