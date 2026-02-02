#!/bin/bash

W=600
H=400

while true
do
    ACTION=$(zenity --list --title="GUI DBMS" --width=$W --height=$H --column="Action" "Create Database" "List Databases" "Connect To Database" "Drop Database" "Exit")
    [[ -z $ACTION || $ACTION == "Exit" ]] && break

    case $ACTION in
        "Create Database")
            DBNAME=$(zenity --entry --title="Create DB" --width=$W --height=$H --text="Enter DB name:")
            [[ -n $DBNAME ]] || continue
            execute_command "CREATE DATABASE $DBNAME"
            zenity --info --title="Success" --width=$W --height=$H --text="DB $DBNAME created!"
        ;;

        "List Databases")
            DBS=$(ls "$DB_DIR")
            zenity --info --title="Databases" --width=$W --height=$H --text="${DBS:-No DBs}"
        ;;

        "Drop Database")
            DBS=$(ls "$DB_DIR")
            DBNAME=$(zenity --list --title="Drop DB" --width=$W --height=$H --column="DB" $DBS)
            [[ -z $DBNAME ]] && continue
            execute_command "DROP DATABASE $DBNAME"
            zenity --info --title="Done" --width=$W --height=$H --text="DB $DBNAME dropped!"
        ;;

        "Connect To Database")
            DBS=$(ls "$DB_DIR")
            DBNAME=$(zenity --list --title="Connect DB" --width=$W --height=$H --column="DB" $DBS)
            [[ -z $DBNAME ]] && continue

            execute_command "USE $DBNAME"
            [[ -z $CURRENT_DB ]] && zenity --error --title="Error" --width=$W --height=$H --text="Failed to connect!" && continue

            zenity --info --title="Connected" --width=$W --height=$H --text="Connected to $CURRENT_DB"

            while true
            do
                TABLE_ACTION=$(zenity --list --title="DB: $CURRENT_DB" --width=$W --height=$H --column="Action" "Create Table" "List Tables" "Insert Into Table" "Select From Table" "Update Table" "Delete From Table (Rows)" "Drop Table" "Back")
                [[ -z $TABLE_ACTION || $TABLE_ACTION == "Back" ]] && break

                case $TABLE_ACTION in
                    "Create Table")
                        tname=$(zenity --entry --title="Create Table" --width=$W --height=$H --text="Table name:")
                        cols=$(zenity --entry --title="Create Table" --width=$W --height=$H --text="Write Columns as : id int PRIMARY KEY, name string")
                        execute_command "CREATE TABLE $tname ($cols)"
                    ;;

                    "List Tables")
                        tables=$(execute_command "LIST TABLES")
                        zenity --info --title="Tables" --width=$W --height=$H --text="${tables:-No Tables}"
                    ;;

                    "Insert Into Table")
                        tables=$(ls "$DB_DIR/$CURRENT_DB" | grep ".data" | sed 's/\.data//')
                        tname=$(zenity --list --title="Insert Into Table" --width=$W --height=$H --column="Table" $tables)
                        [[ -z $tname ]] && continue
                        vals=$(zenity --entry --title="Insert Into Table" --width=$W --height=$H --text="Values (comma separated, e.g., 1,Ahmed,25):")
                        execute_command "INSERT INTO $tname VALUES($vals)"
                    ;;

                    "Select From Table")
                        tables=$(ls "$DB_DIR/$CURRENT_DB" | grep ".data" | sed 's/\.data//')
                        tname=$(zenity --list --title="Select From Table" --width=$W --height=$H --column="Table" $tables)
                        [[ -z $tname ]] && continue
                        zenity --text-info --title="Table: $tname" --width=$W --height=$H <<EOF
$(print_table_text "$tname")
EOF
                    ;;

                    "Update Table")
                        tables=$(ls "$DB_DIR/$CURRENT_DB" | grep ".data" | sed 's/\.data//')
                        tname=$(zenity --list --title="Update Table" --width=$W --height=$H --column="Table" $tables)
                        [[ -z $tname ]] && continue
                        SET_COL=$(zenity --entry --title="Update Table" --width=$W --height=$H --text="Column to update:")
                        SET_VAL=$(zenity --entry --title="Update Table" --width=$W --height=$H --text="New value:")
                        WHERE_COL=$(zenity --entry --title="Update Table" --width=$W --height=$H --text="Where column:")
                        WHERE_VAL=$(zenity --entry --title="Update Table" --width=$W --height=$H --text="Where value:")
                        execute_command "UPDATE $tname SET $SET_COL=$SET_VAL WHERE $WHERE_COL=$WHERE_VAL"
                    ;;

                    "Delete From Table (Rows)")
                        tables=$(ls "$DB_DIR/$CURRENT_DB" | grep ".data" | sed 's/\.data//')
                        tname=$(zenity --list --title="Delete From Table" --width=$W --height=$H --column="Table" $tables)
                        [[ -z $tname ]] && continue
                        WHERE_COL=$(zenity --entry --title="Delete From Table" --width=$W --height=$H --text="Where column:")
                        WHERE_VAL=$(zenity --entry --title="Delete From Table" --width=$W --height=$H --text="Where value:")
                        execute_command "DELETE FROM $tname WHERE $WHERE_COL=$WHERE_VAL"
                    ;;

                    "Drop Table")
                        tables=$(ls "$DB_DIR/$CURRENT_DB" | grep ".data" | sed 's/\.data//')
                        tname=$(zenity --list --title="Drop Table" --width=$W --height=$H --column="Table" $tables)
                        [[ -z $tname ]] && continue
                        execute_command "DROP TABLE $tname"
                    ;;
                esac
            done
        ;;
    esac
done

