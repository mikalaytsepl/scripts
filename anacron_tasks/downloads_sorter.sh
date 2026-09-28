#!/bin/bash

USERNAME="miko"
SORTING_DIR="/home/$USERNAME/Downloads"
SORTING_HOME="/home/$USERNAME/"

# going over preparation and initializing directories if that's the first run
dirs_needed=( "Downloads" "disk_images" "Pictures" "Documents" "data_files" "code_files" "archives" )

for dir in ${dirs_needed[@]}; do
	if [ ! -d "$SORTING_HOME/$dir" ]; then
		mkdir "$SORTING_HOME/$dir"
	fi
done
