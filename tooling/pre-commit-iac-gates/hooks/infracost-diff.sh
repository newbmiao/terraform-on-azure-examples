#!/bin/sh
set -eu

root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd -P)"
cd "${root}"

report_dir=".reports"
current_report="${report_dir}/infracost-current.json"
previous_report="${report_dir}/infracost-previous.json"
diff_report="${report_dir}/infracost-diff.txt"
temp_dir="${TMPDIR:-/tmp}"
next_report="$(mktemp "${temp_dir%/}/infracost-current.XXXXXX")"
next_diff="$(mktemp "${temp_dir%/}/infracost-diff.XXXXXX")"
old_summary="$(mktemp "${temp_dir%/}/infracost-old.XXXXXX")"
new_summary="$(mktemp "${temp_dir%/}/infracost-new.XXXXXX")"

trap 'rm -f "${next_report}" "${next_diff}" "${old_summary}" "${new_summary}"' 0 HUP INT TERM

mkdir -p "${report_dir}"

infracost scan . --json > "${next_report}"

baseline_report="${next_report}"
if [ -s "${current_report}" ]; then
  baseline_report="${current_report}"
fi

infracost inspect --file "${baseline_report}" --summary --no-color > "${old_summary}"
infracost inspect --file "${next_report}" --summary --no-color > "${new_summary}"
diff_status=0
diff -u -L previous -L current "${old_summary}" "${new_summary}" > "${next_diff}" || diff_status=$?
if [ "${diff_status}" -gt 1 ]; then
  exit "${diff_status}"
fi

cp "${baseline_report}" "${previous_report}"
mv "${next_report}" "${current_report}"
mv "${next_diff}" "${diff_report}"

cat "${new_summary}" "${diff_report}"

printf '%s\n' \
  "Infracost current:  ${current_report}" \
  "Infracost previous: ${previous_report}" \
  "Infracost diff:     ${diff_report}"
