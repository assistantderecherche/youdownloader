#!/bin/bash

# default tag name
export tag='curr'

proj_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/"
export proj_dir

#export server=digger
export server=localhost
[ -f "$(dirname "${BASH_SOURCE[0]}")/config.local.sh" ] && \
    source "$(dirname "${BASH_SOURCE[0]}")/config.local.sh"
