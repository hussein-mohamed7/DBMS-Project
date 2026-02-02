#!/bin/bash

while true
do
    echo "---- Main Menu ----"
    echo "1) Create Database"
    echo "2) List Databases"
    echo "3) Connect To Database"
    echo "4) Drop Database"
    echo "5) Exit"
    read -p "Choose option: " opt

    case $opt in
        1)
            read -p "DB name: " db
            execute_command "CREATE DATABASE $db"
            ;;
        2)
            ls "$DB_DIR"
            ;;
        3)
            read -p "DB to connect: " db
            execute_command "USE $db"
            [[ -z "$CURRENT_DB" ]] && { echo "Failed to connect"; continue; }

            while true
            do
                echo "---- Database Menu: $CURRENT_DB ----"
                echo "1) Create Table"
                echo "2) List Tables"
                echo "3) Insert Into Table"
                echo "4) Select From Table"
                echo "5) Update Table"
                echo "6) Delete From Table (rows)"
                echo "7) Drop Table"
                echo "8) Back to Main Menu"
                read -p "Choose option: " t_opt

                case $t_opt in
                    1)
                        read -p "Enter table name and columns: " input
                        execute_command "CREATE TABLE $input"
                        ;;
                    2)
                        execute_command "LIST TABLES"
                        ;;
                    3)
                        read -p "Enter insert command: " input
                        execute_command "$input"
                        ;;
                    4)
                        read -p "Enter select command: " input
                        execute_command "$input"
                        ;;
                    5)
                        read -p "Enter update command: " input
                        execute_command "$input"
                        ;;
                    6)
                        read -p "Enter delete command: " input
                        execute_command "$input"
                        ;;
                    7)
                        read -p "Table name to drop: " tname
                        execute_command "DROP TABLE $tname"
                        ;;
                    8)
                        break
                        ;;
                    *)
                        echo "Invalid option"
                        ;;
                esac
            done
            ;;
        4)
            read -p "DB to drop: " db
            execute_command "DROP DATABASE $db"
            ;;
        5)
            exit
            ;;
        *)
            echo "Invalid option"
            ;;
    esac
done

