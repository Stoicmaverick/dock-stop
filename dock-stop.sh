#!/usr/bin/env bash
set -u

if ! command -v docker >/dev/null 2>&1; then
    printf 'Docker CLI is required.\n' >&2
    exit 1
fi

cd -P -- . || exit 1
root=${PWD%/}
status=0
found=0

if ! container_ids=$(docker container ls --quiet --no-trunc \
    --filter 'label=com.docker.compose.project' \
    --filter 'label=com.docker.compose.project.working_dir'); then
    exit 1
fi

while IFS= read -r id && [[ -n "$id" ]]; do
    # Keep a trailing period so Bash preserves any newlines in the directory name.
    if ! details=$(docker container inspect \
        --format '{{.HostConfig.AutoRemove}}:{{index .Config.Labels "com.docker.compose.project.working_dir"}}.' \
        "$id"); then
        status=1
        continue
    fi

    auto_remove=${details%%:*}
    directory=${details#*:}
    directory=${directory%.}

    # Match descendants and skip paths that resolve through directory symlinks.
    [[ "$directory" == "$root/"?* && "$directory" != "$PWD" ]] || continue
    (cd -P -- "$directory" && [[ "$PWD" == "$directory" ]]) 2>/dev/null || continue
    found=1

    if [[ "$auto_remove" != false ]]; then
        printf 'Skipping %s in %s. Auto-remove can delete anonymous volumes.\n' \
            "$id" "$directory" >&2
        status=1
    else
        printf 'Stopping %s in %s\n' "$id" "$directory"
        docker container stop "$id" >/dev/null || status=1
    fi
done <<< "$container_ids"

if (( ! found )); then
    printf 'No running Compose containers found in subdirectories.\n'
fi
exit "$status"
