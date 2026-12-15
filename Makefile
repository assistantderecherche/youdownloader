VENV   := .venv
PYTHON := $(VENV)/bin/python
PIP    := $(VENV)/bin/pip

.DEFAULT_GOAL := help
.PHONY: help venv install get3 get4 clean

###  
### DETAILS:
###  
### Run YouTube video or audio extractor on the server
### Fetch the result and put it to the video/audio directory
### 	
### Audio example:
###      make get3 url='https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' tag=hitUpper
###      EQUIVALENT TO : get3.sh 'https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' hitUpper
### 	
### Video example:
###      make get4 url='https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' tag=hitUpper
###      EQUIVALENT TO : get4.sh 'https://youtu.be/O0jOeCzzcZA?si=QHNBLO855ifjmZ73' hitUpper
### 	

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make \033[36m<target>\033[0m\n\nTargets:\n"} \
		/^[a-zA-Z0-9_-]+:.*##/ { printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)
	@sed -ne '/@sed/!s/### //p' $(MAKEFILE_LIST)

config.local.sh: ## create a local config from the example template
	@cp examples/config.local.example $@

## 
## Sentinel file: only re-runs when requirements.txt changes or venv is missing
## This is used only if a local .venv is used
##
$(VENV)/.installed: requirements.txt
	@test -d $(VENV) || python3 -m venv $(VENV)
	@$(PIP) install -qqq --upgrade pip
	@$(PIP) install -qqq -r requirements.txt
	@$(PIP) install -qqq -U yt-dlp
	@touch $@

update:
	@$(PIP) install -qqq -U yt-dlp
	@$(PIP) install -qqq --upgrade pip

venv: $(VENV)/.installed ## Create/update the virtualenv

install: venv update config.local.sh  ## create .venv. Has to sudo dnf install python3-devel gcc for it to succeed

get3: install update ## download an mp3 (audio)
	@./get3.sh "$(url)" "$(tag)"

get4: install update ## download an mp4 (video)
	@./get4.sh "$(url)" "$(tag)"

clean: ## Remove the virtualenv
	rm -rf $(VENV)

