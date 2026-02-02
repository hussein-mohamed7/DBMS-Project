#!/bin/bash
execute_command() {
local cmd=$(echo "$1" | tr -d ';')

if [[ $cmd =~ ^CREATE\ DATABASE\ ([a-zA-Z_][a-zA-Z0-9_]*)$ ]]
then
    dbname="${BASH_REMATCH[1]}"
    if [[ -d "$DB_DIR/$dbname" ]]
    then
        echo "Database exists"
    else
        mkdir "$DB_DIR/$dbname"
        echo "Database $dbname created"
    fi
    return
fi


if [[ $cmd =~ ^DROP\ DATABASE\ ([a-zA-Z_][a-zA-Z0-9_]*)$ ]]
then
    dbname="${BASH_REMATCH[1]}"
    if [[ -d "$DB_DIR/$dbname" ]]
    then
        rm -r "$DB_DIR/$dbname"
        echo "Database dropped"
    else
        echo "Database not exist"
    fi
    return
fi


if [[ $cmd =~ ^USE\ ([a-zA-Z_][a-zA-Z0-9_]*)$ ]]
then
    dbname="${BASH_REMATCH[1]}"
    if [[ -d "$DB_DIR/$dbname" ]]
    then
        CURRENT_DB="$dbname"
        echo "Using $CURRENT_DB"
    else
        echo "Database not exist"
    fi
    return
fi



 if [[ $cmd =~ ^CREATE\ TABLE\ ([a-zA-Z_][a-zA-Z0-9_]*)\ \((.*)\)$ ]]
 then
        [[ -z $CURRENT_DB ]] && echo "No DB selected" && return
        tname="${BASH_REMATCH[1]}"
        cols_def="${BASH_REMATCH[2]}"
        META="$DB_DIR/$CURRENT_DB/$tname.meta"
        DATA="$DB_DIR/$CURRENT_DB/$tname.data"
        [[ -f $DATA ]] && echo "Table exists" && return
        touch "$META" "$DATA"
        IFS=',' read -ra cols <<< "$cols_def"
        for col in "${cols[@]}"
        do
            col=$(echo "$col" | xargs)
            if [[ $col =~ ^([a-zA-Z_][a-zA-Z0-9_]*)\ (int|string)(\ PRIMARY\ KEY)?$ ]]
            then
                cname="${BASH_REMATCH[1]}"
                dtype="${BASH_REMATCH[2]}"
                pk="n"
                [[ "${BASH_REMATCH[3]}" == " PRIMARY KEY" ]] && pk="y"
                echo "$cname:$dtype:$pk" >> "$META"
            else
                echo "Invalid column definition: $col"
            fi
        done
        echo "Table $tname created"
        return
    fi


if [[ $cmd =~ ^LIST\ TABLES$ ]]
then
    [[ -z $CURRENT_DB ]] && echo "No DB selected" && return
    tables=$(ls "$DB_DIR/$CURRENT_DB" 2>/dev/null | grep '\.meta$' | sed 's/\.meta//')
    if [[ -z $tables ]]
    then
        echo "No tables found"
    else
        echo "$tables"
    fi
    return
fi



    if [[ $cmd =~ ^INSERT\ INTO\ ([a-zA-Z_][a-zA-Z0-9_]*)\ VALUES\((.*)\)$ ]]
    then
        [[ -z $CURRENT_DB ]] && echo "No DB selected" && return
        tname="${BASH_REMATCH[1]}"
        vals="${BASH_REMATCH[2]}"
        META="$DB_DIR/$CURRENT_DB/$tname.meta"
        DATA="$DB_DIR/$CURRENT_DB/$tname.data"
        [[ ! -f "$META" ]] && echo "Table not exist" && return
        IFS=',' read -ra values <<< "$vals"
        i=0; row=""
        while IFS=: read col dtype pk
        do
            value=$(echo "${values[$i]}" | xargs)
            validate_type "$dtype" "$value" || { echo "Invalid $dtype for $col"; return; }
            check_pk "$pk" "$value" "$DATA" || { echo "PK exists!"; return; }
            row+="$value:"; ((i++))
        done < "$META"
        echo "${row::-1}" >> "$DATA"
        echo "Row inserted"
        return
    fi



    if [[ $cmd =~ ^SELECT\ \*\ FROM\ ([a-zA-Z_][a-zA-Z0-9_]*)$ ]]
    then
        [[ -z $CURRENT_DB ]] && echo "No DB selected" && return
        print_table_text "${BASH_REMATCH[1]}"
        return
    fi



if [[ $cmd =~ ^DELETE\ FROM\ ([a-zA-Z_][a-zA-Z0-9_]*)\ WHERE\ ([a-zA-Z_][a-zA-Z0-9_]*)=(.*)$ ]]
then
    [[ -z $CURRENT_DB ]] && echo "No DB selected" && return
    tname="${BASH_REMATCH[1]}"
    where_col="${BASH_REMATCH[2]}"
    where_val="${BASH_REMATCH[3]}"

    META="$DB_DIR/$CURRENT_DB/$tname.meta"
    DATA="$DB_DIR/$CURRENT_DB/$tname.data"
    [[ ! -f "$DATA" ]] && echo "Table not exist" && return

    where_index=$(awk -F: -v col="$where_col" '{if($1==col) print NR}' "$META")
    [[ -z $where_index ]] && echo "Column not found" && return

    tmpfile=$(mktemp)
    while IFS= read -r line
    do
        field=$(echo "$line" | cut -d: -f$where_index)
        if [[ "$field" != "$where_val" ]]
        then
            echo "$line" >> "$tmpfile"
        fi
    done < "$DATA"

    mv "$tmpfile" "$DATA"
    echo "Delete attempted"
    return
fi




    if [[ $cmd =~ ^UPDATE\ ([a-zA-Z_][a-zA-Z0-9_]*)\ SET\ ([a-zA-Z_][a-zA-Z0-9_]*)=(.*)\ WHERE\ ([a-zA-Z_][a-zA-Z0-9_]*)=(.*)$ ]]
    then
        [[ -z $CURRENT_DB ]] && echo "No DB selected" && return
        tname="${BASH_REMATCH[1]}"
        set_col="${BASH_REMATCH[2]}"
        set_val="${BASH_REMATCH[3]}"
        where_col="${BASH_REMATCH[4]}"
        where_val="${BASH_REMATCH[5]}"
        META="$DB_DIR/$CURRENT_DB/$tname.meta"
        DATA="$DB_DIR/$CURRENT_DB/$tname.data"
        [[ ! -f "$DATA" ]] && echo "Table not exist" && return

        set_index=$(awk -F: -v col="$set_col" '{if($1==col) print NR}' "$META")
        where_index=$(awk -F: -v col="$where_col" '{if($1==col) print NR}' "$META")

        tmpfile=$(mktemp)
        while IFS= read -r line
        do
            field=$(echo "$line" | cut -d: -f$where_index)
            if [[ "$field" == "$where_val" ]]
            then
                row=""
                for ((i=1;i<= $(awk 'END{print NR}' "$META");i++))
                do
                    if [[ $i -eq $set_index ]]
                    then
                        row+="$set_val:"
                    else
                        row+=$(echo "$line" | cut -d: -f$i)":" 
                    fi
                done
                line="${row::-1}"
            fi
            echo "$line" >> "$tmpfile"
        done < "$DATA"
        mv "$tmpfile" "$DATA"
        echo "Update attempted"
        return
    fi


if [[ $cmd =~ ^DROP\ TABLE\ ([a-zA-Z_][a-zA-Z0-9_]*)$ ]]
then
    [[ -z $CURRENT_DB ]] && echo "No DB selected" && return
    tname="${BASH_REMATCH[1]}"
    META="$DB_DIR/$CURRENT_DB/$tname.meta"
    DATA="$DB_DIR/$CURRENT_DB/$tname.data"
    if [[ -f "$DATA" ]]
    then
        rm -f "$META" "$DATA"
        echo "Table $tname deleted"
    else
        echo "Table does not exist!"
    fi
    return
fi
 

  echo "Invalid command!"
}

