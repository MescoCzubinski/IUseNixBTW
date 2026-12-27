#!/usr/bin/env bash

# backup-files  mirror Notes, Projects, Pictures, Saved and the NixOS config to the Backup disk

set -e

dest=/run/media/mieszko/Backup/Auto

mirror() {
    rsync -avh --mkpath "${@:3}" "$1/" "$dest/$2/"
}

mirror ~/Notes Notes
mirror ~/Projects Projects --exclude='.venv' --exclude='node_modules'
mirror ~/Pictures Pictures --delete
mirror ~/Saved Saved --delete
mirror ~/.nixos NixOS --delete
