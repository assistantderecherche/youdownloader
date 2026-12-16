#!/bin/bash

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1
source "$script_dir/config.sh"

export workDir=mp3/
if [ ! -d ${workDir} ]; then
	mkdir ${workDir}
fi

export audioDir=${HOME}/Music/YouTube/

# split mp3 into 30 minute chunks
export segmentTime=1800
