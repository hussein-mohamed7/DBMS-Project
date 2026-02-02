#!/bin/bash
print_table_text() {
    local table="$1"
    local meta="$DB_DIR/$CURRENT_DB/$table.meta"
    local data="$DB_DIR/$CURRENT_DB/$table.data"

    if [[ ! -f "$data" ]]
    then
        echo "Table does not exist!"
        return
    fi

    header=""
    while IFS=: read -r col dtype pk
    do
        header+="$col | "
    done < "$meta"

    header="${header::-3}"
    echo "$header"
    echo "--------------------------------"

    while IFS=: read -r line
    do
        row=$(echo "$line" | sed 's/:/ | /g')
        echo "$row"
    done < "$data"
}

validate_type() {
    local dtype=$1
    local value=$2

    if [[ $dtype == "int" ]]
    then
        if [[ ! $value =~ ^[0-9]+$ ]]
        then
            return 1
        else
            return 0
        fi
    else
        return 0
    fi
}

check_pk() {
    local pk=$1 value=$2 datafile=$3

    if [[ $pk == "y" && $(cut -d: -f1 "$datafile" | grep -w "$value") ]]
    then
        return 1
    else
        return 0
    fi
}

