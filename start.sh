#!/bin/bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

docker build -t dotfiles .
docker run --rm -it -v "$PWD":/root/dotfiles dotfiles
