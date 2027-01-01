#!/usr/bin/env bash
# Tests update-nuke.sh, offline and on temporary files only.

set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKSUMS="${DIR}/fixtures/checksums.txt"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FORMULA="${TMP}/nuke.rb"
FAILED=0

# expect <ok|error> <changed|same> <description> <version> [checksums]
expect()
{
  local status=ok changed=same
  cp "${FORMULA}" "${TMP}/before"
  "${DIR}/update-nuke.sh" "$4" "${5:-${CHECKSUMS}}" "${FORMULA}" >"${TMP}/log" 2>&1 || status=error
  cmp -s "${FORMULA}" "${TMP}/before" || changed=changed
  if [[ "${status} ${changed}" == "$1 $2" ]]
  then
    echo "ok: $3"
  else
    echo "FAILED: $3: expected $1 $2, got ${status} ${changed}"
    cat "${TMP}/log"
    FAILED=1
  fi
}

# A formula without releases
echo 'head "https://github.com/amantham20/nuke_rm.git", branch: "main"' >"${FORMULA}"

expect ok same "1.x releases are ignored" v1.0.2
for version in "" v2 2.0 2.0.0-rc.1 v2.0.0.1 02.0.0 "2.0.0;id" $'2.0.0\n3.0.0' vv2.0.0
do
  expect error same "version '${version}' is rejected" "${version}"
done

expect error same "missing checksum file" v2.0.0 "${TMP}/nope"
grep -v darwin-arm64 "${CHECKSUMS}" >"${TMP}/bad"
expect error same "missing checksum" v2.0.0 "${TMP}/bad"
cat "${CHECKSUMS}" "${CHECKSUMS}" >"${TMP}/bad"
expect error same "duplicate checksums" v2.0.0 "${TMP}/bad"
sed 's/^.\(.*linux-amd64\)/\1/' "${CHECKSUMS}" >"${TMP}/bad"
expect error same "short checksum" v2.0.0 "${TMP}/bad"
sed 's/^.\(.*linux-arm64\)/g\1/' "${CHECKSUMS}" >"${TMP}/bad"
expect error same "checksum that is not hexadecimal" v2.0.0 "${TMP}/bad"

expect ok changed "first release" v2.0.0
expect ok same "same release again" 2.0.0
while read -r sum name
do
  found="$(grep -A1 "/v2.0.0/${name}\"" "${FORMULA}")"
  if [[ "${found}" != *"sha256 \"${sum}\""* ]]
  then
    echo "FAILED: wrong checksum for ${name}"
    FAILED=1
  fi
done <"${CHECKSUMS}"
if grep -n '@[A-Z]' "${FORMULA}"
then
  echo "FAILED: placeholders left" && FAILED=1
fi
ruby -c "${FORMULA}" >/dev/null || FAILED=1

expect ok changed "newer release" v2.9.0
expect ok changed "numbers compare as numbers" v2.10.0
expect ok same "older release is ignored" v2.9.1
sed 's/^./0/' "${CHECKSUMS}" >"${TMP}/changed"
expect error same "files of a release changed afterwards" v2.10.0 "${TMP}/changed"

exit "${FAILED}"
