#/bin/env bash

CLIPNOW=$(wl-paste | sha1sum)

niri msg action screenshot

while [ "$(wl-paste | sha1sum)" = "$CLIPNOW" ]; do
	sleep .05
done

source /run/secrets/bansheeshare2/env
export BANSHEESHARE2_KEY

bansheeshare2 ~/screenshots/$(ls -t ~/screenshots/ | head -n 1) 
