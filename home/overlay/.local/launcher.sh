#!/bin/sh
# GA36-OS launcher: start Kennel; fall back to Puppy if Kennel cannot start.
if [ -x /home/player/ports/kennel/kennel ]; then
    /home/player/ports/kennel/kennel || exec /usr/bin/puppy
fi
exec /usr/bin/puppy
