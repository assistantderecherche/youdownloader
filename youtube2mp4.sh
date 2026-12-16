#!/bin/bash

source config4.sh

url=$1
if [ -z "$url" ]; 
then
	echo -e "Usage:"
	echo -e "  youtube2mp4.sh <url> <tag> (to specify the output name: tag.mp4"
	echo -e "    url is the one that is obtained by copying the shared link, not the one in the browser"
	echo -e "    url should be surrounded by single ticks as in 'url'"
    echo -e "    tag to specify the ouptput name: tag.mp4. Defaults to curr"
	echo -e "For example:"
	echo -e "  youtube2mp4.sh 'https://www.youtube.com/watch?v=vJqgfJZix78&t=4753s' platonov"
	echo -e "  youtube2mp4.sh 'https://www.youtube.com/watch?v=vJqgfJZix78&t=4753s'\n"
	exit 0
fi

tag='curr'
if [ -n "$2" ]; then
	tag=$2
fi

# use shared environment if it is available, else use local '.venv' 
if [ -f /venv/youdownloader/bin/activate ]; then
    # shellcheck source=/dev/null
	source /venv/youdownloader/bin/activate
    /venv/youdownloader/bin/pip install -qq -U yt-dlp
    /venv/youdownloader/bin/pip install -qq --upgrade pip
else
    # shellcheck source=/dev/null
	source .venv/bin/activate
    .venv/bin/pip install -qq -U yt-dlp
    .venv/bin/pip install -qq --upgrade pip
fi


if [ ! -d "${workDir}" ]; then
	mkdir "${workDir}"
fi

# otherwise work files are placed into the proj dir (??)
cd "$workDir" || exit
echo "downloading $url"

# the latest wins
out_name="${tag}.mp4"
if [ -e "$out_name" ]; then
  rm "$out_name"
fi

title=$(yt-dlp -q --no-warnings --print title "$url") || exit
echo title: "$title"

yt-dlp -q --no-warnings --progress \
    -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]" \
    -o "${out_name}" "$url" || exit
echo "... done"

# log the transaction
transactionLog="${tag}.log"
rm -f "$transactionLog"
for info in "server: $server" "file: $out_name" "title: $title" "url: $url"; do 
    echo "$info" >> "${transactionLog}"
done

# append the transaction to logs
log_file="log.txt"
cat "${transactionLog}" >> "${log_file}"
echo "" >> "${log_file}"

