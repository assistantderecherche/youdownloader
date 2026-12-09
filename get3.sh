#!/bin/bash

source config3.sh

#
# Run YouTube audio extractor on the server; fetch the result
#
#
# For example:
# get3.sh 'https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' hitUpper
#

url=$1
if [ -z "$url" ]; then
	echo -e '\nURL is missing, stopping\n' && exit 0
fi

tag='curr'
if [ -n "$2" ]; then
	tag="$2"
fi

if [ ! -d "$audioDir" ]; then
	mkdir "$audioDir"
fi

# use ssh to run the command and scp to get the results
finished=1
# shellcheck disable=SC2029
ssh "${server}" "cd ${proj_dir} && \
    ./youtube2mp3.sh $(printf '%q ' "$@")" \
    || finished=0
status=$?

if [ "$finished" -eq 1 ]; then
    echo "copying to $audioDir"
	server_mp3="${proj_dir}${workDir}${tag}*.mp3"
	server_transaction_log="${proj_dir}${workDir}${tag}.log"
	server__log="${proj_dir}${workDir}log.txt"

    ok=1
    scp "${server}":"${server_mp3}" "${audioDir}" || ok=0
    scp "${server}":"${server_transaction_log}" "${audioDir}" || ok=0

    #cleanup
    # shellcheck disable=SC2029
    if [ "$ok" -eq 1 ]; then
        echo -n "cleanup "
        scp "${server}":"${server__log}" "${audioDir}"
	    ssh "${server}" "rm -f ${server_mp3}" 
	    ssh "${server}" "rm -f ${server_transaction_log}" 
	    rm -f "${server_mp3}"
	    rm -f "${server_transaction_log}"
        echo "... done"
    fi
else
    echo "download failed with status $status"
fi

