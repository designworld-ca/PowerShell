#!/bin/bash
# 2026-12-20 v2 — Preview by default, use additive copies and stop on the first error.
# Bash + configured rclone remote. Usage: MEDIA_ROOT=/path/to/media bash rclonesync.sh [--apply]
# Set MEDIA_REMOTE to a remote name without a colon. Existing files can be replaced.
set -eu
[[ $# -le 1 ]] || exit 2
case ${1:---dry-run} in
  --dry-run) flags=(--dry-run) ;;
  --apply) flags=() ;;
  *) exit 2 ;;
esac
root=${MEDIA_ROOT:?Set MEDIA_ROOT to the local media directory}
remote=${MEDIA_REMOTE:-Music}
[[ $root == /* && $remote =~ ^[A-Za-z0-9_-]+$ ]] || exit 2
for folder in music "Music Videos"; do
    [[ -d "$root/$folder" ]] || { echo "Missing $folder" >&2; exit 1; }
done
rclone copy "$root/music" "$remote:/Music" "${flags[@]}"
rclone copy "$root/Music Videos" "$remote:/MusicVideos" "${flags[@]}"
echo 'Both copy operations completed'
