Simple YouTube vide and audio downloader

main targets to run: get3, get4 to download audio/video accordingly

Make help output:

Usage: make <target>

Targets:
  help          Show this help
  venv          Create/update the virtualenv
  install       create .venv. Has to sudo dnf install python3-devel gcc for it to succeed
  get3          download an mp3 (audio)
  get4          download an mp4 (video)
  clean         Remove the virtualenv

DETAILS:

Run YouTube video or audio extractor on the server
Fetch the result and put it to the video/audio directory

config.local.sh specifies the server:
    see examples/config.local.example
    created during make install if not present
    defaults to using localhost but can be any server with keyless ssh connection and copy of the code in proj/youdownloader/

Audio example:
     make get3 url='https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' tag=hitUpper
     EQUIVALENT TO : get3.sh 'https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' hitUpper

Video example:
     make get4 url='https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' tag=hitUpper
     EQUIVALENT TO : get4.sh 'https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' hitUpper

youtube2mp3.sh and youtube2mp4.sh are lower level scripts called from make

Usage:
  youtube2mp3.sh <url> <tag>
    url is the one that is obtained by copying the shared link, not the one in the browser
    url should be surrounded by single ticks as 'url'
    tag to specify the ouptput name: tag.mp3. Defaults to curr
For example:
  youtube2mp3.sh 'https://www.youtube.com/watch?v=vJqgfJZix78&t=4753s' platonov
  youtube4mp3.sh 'https://www.youtube.com/watch?v=vJqgfJZix78&t=4753s'

Usage:
  youtube2mp4.sh <url> <tag> (to specify the output name: tag.mp4
    url is the one that is obtained by copying the shared link, not the one in the browser
    url should be surrounded by single ticks as in 'url'
    tag to specify the ouptput name: tag.mp4. Defaults to curr
For example:
  youtube2mp4.sh 'https://www.youtube.com/watch?v=vJqgfJZix78&t=4753s' platonov
  youtube2mp4.sh 'https://www.youtube.com/watch?v=vJqgfJZix78&t=4753s'

