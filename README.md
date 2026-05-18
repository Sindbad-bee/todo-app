# To-Do List Application — README

**Course:** Operating Systems (CPE 212 / EC 342)  
**University:** Pharos University in Alexandria  
**Lecturer:** Prof. Dr. Saleh ElShehaby  
**Semester:** Spring 2025–2026

---

## Group Members

|         Name       |      ID     |s

| [Omar Tarek Ahmed] | [202304509] |




## How to Run the Script

### 1. Make the script executable (first time only)
```bash
chmod +x todo.sh
```

### 2. Run the application
```bash
./todo.sh
```

The app will launch an interactive menu in your terminal. All tasks are saved automatically to `tasks.csv` in the same directory.

---

## Implemented Features

| # | Feature | Description |
|---|---------|-------------|
| 1 | **Add Task** | Creates a new task with a title, auto-assigned ID, creation date, and optional due date |
| 2 | **View Tasks** | Displays all tasks in a colour-coded formatted table (yellow = Pending, green = Completed) |
| 3 | **Edit Task** | Modify the title and/or due date of any existing task |
| 4 | **Delete Task** | Remove a task by its ID with confirmation prompt |
| 5 | **Mark as Completed** | Change a task's status from Pending to Completed |
| 6 | **Search Tasks** | Case-insensitive keyword search across task titles |
| 7 | **Statistics** | Shows total, completed, and pending task counts |
| — | **Persistent Storage** | All data stored in `tasks.csv` (survives script restarts) |
| — | **Input Validation** | Empty title, numeric ID, and date format (YYYY-MM-DD) checks with clear error messages |

---

## Required Bash Concepts Checklist

| Concept | Where Used |
|---------|-----------|
| **Variables** | `TASKS_FILE`, `HEADER`, colour variables, `task_id`, `new_title`, etc. |
| **Conditionals (`if/elif/else`)** | `validate_date`, `task_exists`, empty-input checks, `main` loop guard |
| **Conditionals (`case`)** | Main menu dispatcher (`show_menu` → `main`), `show_stats` status counting |
| **Loops (`while`)** | Main application loop in `main()`, input-retry loops in every function |
| **Loops (`for`)** | Iterating over `task_lines` array in `view_tasks`, `search_tasks`, `show_stats` |
| **Functions** | Every feature is its own function: `add_task`, `view_tasks`, `edit_task`, `delete_task`, `mark_completed`, `search_tasks`, `show_stats`, `get_next_id`, `validate_date`, `task_exists`, `init_file` |
| **Arrays** | `mapfile -t task_lines` loads CSV lines into a Bash array; iterated with `for` |
| **File Handling** | `>>` (append), `>` (overwrite/redirect), `grep`, `grep -v`, `cut`, `awk`, `mktemp` |
| **User Input Validation** | All inputs validated; errors printed in red with `[ERROR]` prefix |
| **Error Handling** | Invalid IDs, missing tasks, wrong date formats, empty fields all handled gracefully |

---

## CSV File Format (`tasks.csv`)

```
ID,Title,Status,Date,DueDate
1,Buy groceries,Pending,2026-05-18,2026-05-20
2,Finish OS project,Completed,2026-05-18,2026-05-18
```

| Column | Description |
|--------|-------------|
| `ID` | Unique auto-incremented integer |
| `Title` | Task description (commas stripped automatically) |
| `Status` | `Pending` or `Completed` |
| `Date` | Creation date (auto-set to today, format YYYY-MM-DD) |
| `DueDate` | User-specified deadline or `N/A` |

---

## Special Usage Notes

- **Do not manually edit `tasks.csv`** while the script is running to avoid corruption.
- Commas in task titles are **automatically removed** to preserve CSV structure.
- Due dates must follow the **YYYY-MM-DD** format exactly (e.g., `2026-06-01`).
- Enter **`0`** at any ID prompt to cancel the operation and return to the menu.
- The script uses `mktemp` for safe in-place file editing (no data loss on interruption).
- Colour output requires a terminal that supports ANSI escape codes (any standard Linux terminal).

---

## Bonus

This project was uploaded to GitHub with commits for each feature milestone:

```
git init
git add todo.sh tasks.csv README.md
git commit -m "Initial project structure"
# ... one commit per feature
```

> Add your GitHub repository link here: `https://github.com/Sindbad-bee/todo-app`
