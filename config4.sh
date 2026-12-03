#!/bin/bash

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1
source "$script_dir/config.sh"

export workDir=mp4/
export videoDir=${HOME}/Videos/YouTube/
export videoNasDir=${HOME}/nas/QNAP-${USER}/Videos/YouTube/

