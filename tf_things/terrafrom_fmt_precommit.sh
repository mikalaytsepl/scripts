#!/bin/bash

set -e

PRE_COMMIT_FILES=( $(git diff --cached --name-only) ) 
FILES_FOR_FORMAT=()
for file in "${PRE_COMMIT_FILES[@]}"; do
    case "$file" in
        *.tf|*.tfvars)
            FILES_FOR_FORMAT+=("$file")
        ;;
    esac
done

if [ "${#FILES_FOR_FORMAT[@]}" -gt 0 ]; then
    terraform fmt "${FILES_FOR_FORMAT[@]}"
    git add "${FILES_FOR_FORMAT[@]}"
fi