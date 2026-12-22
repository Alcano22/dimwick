#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

target="${1:-.}"
target="${target#./}"
target="${target%/}"
target="${target:-.}"

if [[ ! -f project.godot ]]; then
    echo "Error: project.godot not found, put this script in the project root" >&2
    exit 1
fi

if [[ ! -d "$target" ]]; then
    echo "Error: folder '$target' does not exist" >&2
    exit 1
fi

if [[ "$target" == "." ]]; then
    output="context.txt"
else
    output="context_${target//\//_}.txt"
fi

max_line_length=1000

list_files()
{
    find "$1" \( -name .godot -o -name .git -o -name addons \) -prune -o -type f "${@:2}" -print | sed 's|^\./||' | LC_ALL=C sort
}

dump_file()
{
    printf -- '--- FILE: %s ---\n' "$1"
    awk -v max="$max_line_length" '{ if (length($0) > max) print substr($0, 1, max) " ...[truncated]"; else print }' "$1"
    printf '\n'
}

{
    echo "=== IMAGES AND AUDIO (files per folder) ==="
    list_files . \( -name '*.png' -o -name '*.svg' -o -name '*.wav' -o -name '*.ogg' -o -name '*.mp3' \) \
        | awk '{ if (!sub(/\/[^\/]*$/, "")) $0 = "."; count[$0]++ } END { for (dir in count) print dir ": " count[dir] }' \
        | LC_ALL=C sort
    echo

    dump_file project.godot

    list_files "$target" \( -name '*.gd' -o -name '*.tscn' -o -name '*.tres' -o -name '*.gdshader' \) \
        | while IFS= read -r file; do dump_file "$file"; done
} > "$output"

echo "Wrote $output ($(grep -c '^--- FILE: ' "$output") files, $(du -h "$output" | cut -f1))"
