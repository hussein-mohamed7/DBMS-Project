#!/bin/bash
DB_DIR="./databases"
mkdir -p "$DB_DIR"
CURRENT_DB=""

source ./Functions.sh
source ./executor.sh

MODE=$(zenity --list --width=600 --height=400 --title="DBMS Mode" --column="Mode" "CLI" "GUI" "Exit")
[[ -z $MODE || $MODE == "Exit" ]] && exit

if [[ $MODE == "CLI" ]]
then
    source ./cli.sh
fi

if [[ $MODE == "GUI" ]]
then
    source ./gui.sh
fi
