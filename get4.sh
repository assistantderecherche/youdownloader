#!/bin/bash
#
# Run YouTube video extractor on the server; fetch the result
#
# For example:
# get4.sh 'https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' hitUpper
#

source ./config4.sh

url=$1
if [ -z "$url" ]; then
	echo -e '\nURL is missing, stopping\n' && exit 0
fi

tag='curr'
if [ -n "$2" ]; then
	tag="$2"
fi

if [ ! -d "${videoDir}" ]; then
	mkdir "${videoDir}"
fi

# the NAS dir might not be ssh-fs-mounted as it relies on the midnight crontab
mountpoint="$HOME/nas/QNAP-$LOGNAME"
# deprecated
#mounted=$(df 2>/dev/null | grep "$mountpoint")
mounted=$(findmnt -rn -M "$mountpoint" 2>/dev/null)
if [ -z "$mounted" ]; then
    echo -e "\n==> connecting the NAS dir"
    fusermount -u "${HOME}/nas/QNAP-${LOGNAME}"
	/home/leonid/bin/mountuser
fi

# use ssh to run the command and scp to get the results
finished=1
# shellcheck disable=SC2029
ssh "${server}" \
    "cd ${proj_dir} && ./youtube2mp4.sh ${url} ${tag}" \
    || finished=0
status=$?

if [ "$finished" -eq 1 ]; then
	ok=1

	server_mp4="${proj_dir}${workDir}${tag}.mp4"
	server_log="${proj_dir}${workDir}${tag}.log"
	
    echo "copying from server to local $workDir directory"
	scp "${server}":"${server_mp4}" "${workDir}" || ok=0
	scp "${server}":"${server_log}" "${workDir}" || ok=0
	
	if [ "$ok" -eq 1 ]; then
	    local_mp4="${workDir}${tag}.mp4"
	    local_log="${workDir}${tag}.log"
	    for dest in "${videoDir}" "${videoNasDir}"; do
	        echo "copying to $dest"
	        # if scp succeeds, the source files are removed
	        cp "${local_mp4}" "${dest}" || ok=0
	        cp "${local_log}" "${dest}" || ok=0
	    done
	fi
	
	# cleanup
    # shellcheck disable=SC2029
	if [ "$ok" -eq 1 ]; then
        echo -n "cleanup "
	    ssh "${server}" "rm -f ${server_mp4}" 
	    ssh "${server}" "rm -f ${server_log}" 
	    rm -f "${local_mp4}"
	    rm -f "${local_log}"
        echo "... done"
	fi
else
    echo "download failed with status $status"
fi

