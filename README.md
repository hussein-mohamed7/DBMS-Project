# Bash Shell Script Database Management System (DBMS)

This project is a **Database Management System (DBMS)** implemented using **Bash Shell Scripting**.  
It enables users to **store, manage, and retrieve data from the hard disk** through both a  
**Command Line Interface (CLI)** and a **Graphical User Interface (GUI)**.

---

## 📌 Project Overview

The application provides a **menu-driven CLI** as well as support for **SQL-like commands**.  
Users can manage databases and tables interactively using shell scripts.

Databases are stored as **directories**, and tables are managed as **files** within these directories.

---

## ⚙️ Main Menu Features 

The main menu provides the following options:

- Create Database  
- List Databases  
- Connect To Database  
- Drop Database  

---

## 📂 Database Menu Features

After connecting to a specific database, the user can perform table operations:

- Create Table  
- List Tables  
- Drop Table  
- Insert Into Table  
- Select From Table  
- Delete From Table  
- Update Table  

---

## 🧠 Implementation Notes

- Each **database** is stored as a **directory** in the project path.
- Tables are stored as files inside their corresponding database directory.
- Selected rows are displayed in the terminal in a **clear and readable format**.
- During table creation:
  - The user is prompted to define **column names and data types**.
  - A **primary key** is specified and validated.
- During **insert** and **update** operations:
  - Data types are validated.
  - Primary key uniqueness is enforced.

---

## 🧪 Test Cases

Test case files are located inside the `testcase/` directory.  
These files are used as input during execution and are **not Bash scripts**.

---

DBMS-Project/
├─ files/        # Bash scripts (.sh)
├─ testcase/    # Test case input files (no extension)
├─ video/        # Project explanation video
├─ README.md

