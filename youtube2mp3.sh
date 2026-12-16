#!/bin/bash
source config3.sh

# no url, provide an error message
url=$1
if [ -z "$url" ]; then
	echo -e "Usage:"
    echo -e "  youtube2mp3.sh <url> <tag>"
	echo -e "    url is the one that is obtained by copying the shared link, not the one in the browser"
	echo -e "    url should be surrounded by single ticks as in 'url'"
    echo -e "    tag to specify the ouptput name: tag.mp3. Defaults to curr"
	echo -e "For example:"
	echo -e "  youtube2mp3.sh 'https://www.youtube.com/watch?v=vJqgfJZix78&t=4753s' platonov"
	echo -e "  youtube4mp3.sh 'https://www.youtube.com/watch?v=vJqgfJZix78&t=4753s'\n"
	exit 0
fi

# If $2 is not passed, curr.mp3 will be used for the output
tag='curr'
if [ -n "$2" ]; then
	tag="$2"
fi

# use shared environment if it is available, else use local '.venv' 
if [ -f /venv/youdownloader/bin/activate ]; then
    # shellcheck source=/dev/null
    /venv/youdownloader/bin/pip install --upgrade pip > /dev/null 2>&1
    # shellcheck source=/dev/null
	source /venv/youdownloader/bin/activate
    /venv/youdownloader/bin/pip install -U yt-dlp > /dev/null 2>&1
else
    .venv/bin/pip install --upgrade pip > /dev/null 2>&1
	source .venv/bin/activate
    .venv/bin/pip install -U yt-dlp > /dev/null 2>&1
fi

if [ ! -d ${workDir} ]; then
	mkdir ${workDir}
fi

# otherwise work files are placed into the proj dir (??)
cd "$workDir" || exit

echo "downloading $url"

# the latest wins
out_name="${tag}.mp3"
if [ -e "$out_name" ]; then
  rm "$out_name"
fi

title=$(yt-dlp -q --no-warnings --print title "$url") || exit
echo title: "$title"

yt-dlp -q --no-warnings --progress -x --audio-format mp3 \
    -o "${out_name}" "$url" || exit
echo "... done"

# split mp3 into smaller chunks
duration=$(ffmpeg quiet -i "${out_name}" 2>&1 | grep "Duration"| \
    cut -d ' ' -f 4 | sed s/,// | sed 's@\..*@@g' | \
    awk '{ split($1, A, ":"); split(A[3], B, "."); print 3600*A[1] + 60*A[2] + B[1] }')

echo "total duration = $duration"

if (( duration > 2 * segmentTime )); then
    echo "... splitting into $segmentTime sec chunks"
	ffmpeg -v quiet -i "${out_name}" -f segment -segment_time \
        "$segmentTime" -c copy "${tag}"%01d.mp3
fi

# log the transaction
transactionLog="${tag}.log"
rm -f "$transactionLog"
for info in "server: $server" "file: $out_name" "title: $title" "url: $url"; do 
    echo "$info" >> "${transactionLog}"
done

# append the transaction to logs
log_file="log.txt"
cat "${transactionLog}" >> ${log_file}
echo "" >> ${log_file}

