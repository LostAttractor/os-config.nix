#!/bin/sh
if [ "$EUID" -ne 0 ]
  then echo "Please run as root"
  exit
fi
rsync -rt --delete . /etc/nixos/
NIX_REMOTE=daemon nixos-rebuild "$@" --log-format internal-json -v |& nom --json
