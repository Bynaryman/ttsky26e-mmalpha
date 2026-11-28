#! /bin/sh
set -eu

# Keep an existing checkout (or symlink) intact when the container restarts.
if [ ! -e tt ] && [ ! -L tt ]; then
    cp -R /ttsetup/tt-support-tools tt
fi
