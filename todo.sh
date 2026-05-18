#!/bin/bash

# ============================================================
#   To-Do List Application
#   Course: Operating Systems (CPE 212 / EC 342)
#   Pharos University in Alexandria
# ============================================================

# ---------- Configuration ----------
TASKS_FILE="tasks.csv"
HEADER="ID,Title,Status,Date,DueDate"

# ---------- Colors ----------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# ============================================================
# init_file: Create the CSV file with header if it doesn't exist
# ============================================================
init_file() {
    if [[ ! -f "$TASKS_FILE" ]]; then
        echo "$HEADER" > "$TASKS_FILE"
        echo -e "${GREEN}[INFO]${NC} Task file created: $TASKS_FILE"
    fi
}

# ============================================================
# get_next_id: Calculate the next available task ID
# ============================================================
get_next_id() {
    local max_id=0
    # Load all lines (skipping header) into an array
    mapfile -t lines < <(tail -n +2 "$TASKS_FILE")
    for line in "${lines[@]}"; do
        local id
        id=$(echo "$line" | cut -d',' -f1)
        if [[ "$id" =~ ^[0-9]+$ ]] && (( id > max_id )); then
            max_id=$id
        fi
    done
    echo $(( max_id + 1 ))
}

# ============================================================
# validate_date: Check if a date string is in YYYY-MM-DD format
# ============================================================
validate_date() {
    local date_str="$1"
    if [[ "$date_str" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        return 0
    else
        return 1
    fi
}

# ============================================================
# task_exists: Return 0 if a task with the given ID exists
# ============================================================
task_exists() {
    local search_id="$1"
    grep -q "^${search_id}," "$TASKS_FILE"
}

# ============================================================
# add_task: Prompt user and append a new task to the CSV
# ============================================================
add_task() {
    echo -e "\n${CYAN}${BOLD}=== Add New Task ===${NC}"

    # Title
    local title=""
    while [[ -z "$title" ]]; do
        read -rp "Enter task title: " title
        if [[ -z "$title" ]]; then
            echo -e "${RED}[ERROR]${NC} Title cannot be empty."
        fi
    done

    # Sanitize: remove commas from title to protect CSV structure
    title="${title//,/ }"

    # Creation date (auto)
    local created_date
    created_date=$(date +%Y-%m-%d)

    # Due date (optional)
    local due_date=""
    while true; do
        read -rp "Enter due date (YYYY-MM-DD) or press Enter to skip: " due_date
        if [[ -z "$due_date" ]]; then
            due_date="N/A"
            break
        elif validate_date "$due_date"; then
            break
        else
            echo -e "${RED}[ERROR]${NC} Invalid date format. Use YYYY-MM-DD."
        fi
    done

    local new_id
    new_id=$(get_next_id)
    local status="Pending"

    echo "${new_id},${title},${status},${created_date},${due_date}" >> "$TASKS_FILE"
    echo -e "${GREEN}[SUCCESS]${NC} Task #${new_id} added: \"${title}\""
}

# ============================================================
# view_tasks: Display all tasks in a formatted table
# ============================================================
view_tasks() {
    echo -e "\n${CYAN}${BOLD}=== Task List ===${NC}"

    # Load lines into array (skip header)
    mapfile -t task_lines < <(tail -n +2 "$TASKS_FILE")

    if [[ ${#task_lines[@]} -eq 0 ]]; then
        echo -e "${YELLOW}[INFO]${NC} No tasks found. Add some tasks first!"
        return
    fi

    # Print table header
    printf "${BOLD}%-5s %-30s %-12s %-12s %-12s${NC}\n" \
        "ID" "Title" "Status" "Created" "Due Date"
    printf '%s\n' "$(printf '─%.0s' {1..75})"

    # Iterate over tasks array
    for line in "${task_lines[@]}"; do
        [[ -z "$line" ]] && continue
        local id title status created due
        id=$(echo "$line"      | cut -d',' -f1)
        title=$(echo "$line"   | cut -d',' -f2)
        status=$(echo "$line"  | cut -d',' -f3)
        created=$(echo "$line" | cut -d',' -f4)
        due=$(echo "$line"     | cut -d',' -f5)

        # Color-code by status
        if [[ "$status" == "Completed" ]]; then
            printf "${GREEN}%-5s %-30s %-12s %-12s %-12s${NC}\n" \
                "$id" "$title" "$status" "$created" "$due"
        elif [[ "$status" == "Pending" ]]; then
            printf "${YELLOW}%-5s %-30s %-12s %-12s %-12s${NC}\n" \
                "$id" "$title" "$status" "$created" "$due"
        else
            printf "%-5s %-30s %-12s %-12s %-12s\n" \
                "$id" "$title" "$status" "$created" "$due"
        fi
    done

    printf '%s\n' "$(printf '─%.0s' {1..75})"
    echo -e "Total tasks: ${#task_lines[@]}"
}

# ============================================================
# edit_task: Modify the title and/or due date of a task
# ============================================================
edit_task() {
    echo -e "\n${CYAN}${BOLD}=== Edit Task ===${NC}"
    view_tasks

    local task_id=""
    while true; do
        read -rp "Enter the Task ID to edit (or 0 to cancel): " task_id
        if [[ "$task_id" == "0" ]]; then
            echo "Cancelled."
            return
        fi
        if [[ ! "$task_id" =~ ^[0-9]+$ ]]; then
            echo -e "${RED}[ERROR]${NC} Please enter a valid numeric ID."
            continue
        fi
        if task_exists "$task_id"; then
            break
        else
            echo -e "${RED}[ERROR]${NC} Task #${task_id} not found."
        fi
    done

    # Fetch current values
    local current_line
    current_line=$(grep "^${task_id}," "$TASKS_FILE")
    local cur_title cur_status cur_created cur_due
    cur_title=$(echo "$current_line"   | cut -d',' -f2)
    cur_status=$(echo "$current_line"  | cut -d',' -f3)
    cur_created=$(echo "$current_line" | cut -d',' -f4)
    cur_due=$(echo "$current_line"     | cut -d',' -f5)

    echo -e "Current title : ${YELLOW}${cur_title}${NC}"
    echo -e "Current due   : ${YELLOW}${cur_due}${NC}"

    # New title
    read -rp "New title (Enter to keep \"${cur_title}\"): " new_title
    if [[ -z "$new_title" ]]; then
        new_title="$cur_title"
    else
        new_title="${new_title//,/ }"
    fi

    # New due date
    local new_due=""
    while true; do
        read -rp "New due date YYYY-MM-DD (Enter to keep \"${cur_due}\", type N/A to clear): " new_due
        if [[ -z "$new_due" ]]; then
            new_due="$cur_due"
            break
        elif [[ "$new_due" == "N/A" ]]; then
            break
        elif validate_date "$new_due"; then
            break
        else
            echo -e "${RED}[ERROR]${NC} Invalid date format. Use YYYY-MM-DD."
        fi
    done

    # Rewrite the CSV: replace only the matching line
    local tmp_file
    tmp_file=$(mktemp)
    while IFS= read -r line; do
        if echo "$line" | grep -q "^${task_id},"; then
            echo "${task_id},${new_title},${cur_status},${cur_created},${new_due}"
        else
            echo "$line"
        fi
    done < "$TASKS_FILE" > "$tmp_file"
    mv "$tmp_file" "$TASKS_FILE"

    echo -e "${GREEN}[SUCCESS]${NC} Task #${task_id} updated."
}

# ============================================================
# delete_task: Remove a task by ID
# ============================================================
delete_task() {
    echo -e "\n${CYAN}${BOLD}=== Delete Task ===${NC}"
    view_tasks

    local task_id=""
    while true; do
        read -rp "Enter the Task ID to delete (or 0 to cancel): " task_id
        if [[ "$task_id" == "0" ]]; then
            echo "Cancelled."
            return
        fi
        if [[ ! "$task_id" =~ ^[0-9]+$ ]]; then
            echo -e "${RED}[ERROR]${NC} Please enter a valid numeric ID."
            continue
        fi
        if task_exists "$task_id"; then
            break
        else
            echo -e "${RED}[ERROR]${NC} Task #${task_id} not found."
        fi
    done

    # Confirm deletion
    local confirm=""
    read -rp "Are you sure you want to delete Task #${task_id}? (yes/no): " confirm
    if [[ "$confirm" != "yes" && "$confirm" != "y" ]]; then
        echo "Deletion cancelled."
        return
    fi

    # Remove matching line using grep -v
    local tmp_file
    tmp_file=$(mktemp)
    grep -v "^${task_id}," "$TASKS_FILE" > "$tmp_file"
    mv "$tmp_file" "$TASKS_FILE"

    echo -e "${GREEN}[SUCCESS]${NC} Task #${task_id} deleted."
}

# ============================================================
# mark_completed: Set a task's status to Completed
# ============================================================
mark_completed() {
    echo -e "\n${CYAN}${BOLD}=== Mark Task as Completed ===${NC}"
    view_tasks

    local task_id=""
    while true; do
        read -rp "Enter the Task ID to mark as completed (or 0 to cancel): " task_id
        if [[ "$task_id" == "0" ]]; then
            echo "Cancelled."
            return
        fi
        if [[ ! "$task_id" =~ ^[0-9]+$ ]]; then
            echo -e "${RED}[ERROR]${NC} Please enter a valid numeric ID."
            continue
        fi
        if task_exists "$task_id"; then
            break
        else
            echo -e "${RED}[ERROR]${NC} Task #${task_id} not found."
        fi
    done

    # Check if already completed
    local current_status
    current_status=$(grep "^${task_id}," "$TASKS_FILE" | cut -d',' -f3)
    if [[ "$current_status" == "Completed" ]]; then
        echo -e "${YELLOW}[INFO]${NC} Task #${task_id} is already marked as Completed."
        return
    fi

    # Update status field (field 3) using awk
    local tmp_file
    tmp_file=$(mktemp)
    awk -F',' -v id="$task_id" 'BEGIN{OFS=","} {
        if ($1 == id) $3 = "Completed"
        print
    }' "$TASKS_FILE" > "$tmp_file"
    mv "$tmp_file" "$TASKS_FILE"

    echo -e "${GREEN}[SUCCESS]${NC} Task #${task_id} marked as Completed."
}

# ============================================================
# search_tasks: Search tasks by keyword in title
# ============================================================
search_tasks() {
    echo -e "\n${CYAN}${BOLD}=== Search Tasks ===${NC}"
    local keyword=""
    read -rp "Enter search keyword: " keyword

    if [[ -z "$keyword" ]]; then
        echo -e "${RED}[ERROR]${NC} Keyword cannot be empty."
        return
    fi

    echo -e "\nResults for \"${keyword}\":"
    printf "${BOLD}%-5s %-30s %-12s %-12s %-12s${NC}\n" \
        "ID" "Title" "Status" "Created" "Due Date"
    printf '%s\n' "$(printf '─%.0s' {1..75})"

    local found=0
    # Load into array and search
    mapfile -t task_lines < <(tail -n +2 "$TASKS_FILE")
    for line in "${task_lines[@]}"; do
        [[ -z "$line" ]] && continue
        local title
        title=$(echo "$line" | cut -d',' -f2)
        # Case-insensitive match
        if echo "$title" | grep -qi "$keyword"; then
            local id status created due
            id=$(echo "$line"      | cut -d',' -f1)
            status=$(echo "$line"  | cut -d',' -f3)
            created=$(echo "$line" | cut -d',' -f4)
            due=$(echo "$line"     | cut -d',' -f5)
            printf "%-5s %-30s %-12s %-12s %-12s\n" \
                "$id" "$title" "$status" "$created" "$due"
            (( found++ ))
        fi
    done

    if (( found == 0 )); then
        echo -e "${YELLOW}[INFO]${NC} No tasks matched \"${keyword}\"."
    else
        printf '%s\n' "$(printf '─%.0s' {1..75})"
        echo -e "Found: ${found} task(s)."
    fi
}

# ============================================================
# show_stats: Display summary statistics
# ============================================================
show_stats() {
    echo -e "\n${CYAN}${BOLD}=== Task Statistics ===${NC}"
    mapfile -t task_lines < <(tail -n +2 "$TASKS_FILE")

    local total=0 completed=0 pending=0
    for line in "${task_lines[@]}"; do
        [[ -z "$line" ]] && continue
        (( total++ ))
        local status
        status=$(echo "$line" | cut -d',' -f3)
        case "$status" in
            Completed) (( completed++ )) ;;
            Pending)   (( pending++ ))   ;;
        esac
    done

    echo -e "  Total tasks  : ${BOLD}${total}${NC}"
    echo -e "  Completed    : ${GREEN}${completed}${NC}"
    echo -e "  Pending      : ${YELLOW}${pending}${NC}"
}

# ============================================================
# show_menu: Display the main menu
# ============================================================
show_menu() {
    echo -e "\n${CYAN}${BOLD}╔══════════════════════════════════╗"
    echo -e "║     To-Do List Application       ║"
    echo -e "╚══════════════════════════════════╝${NC}"
    echo -e "  ${BOLD}1.${NC} Add Task"
    echo -e "  ${BOLD}2.${NC} View Tasks"
    echo -e "  ${BOLD}3.${NC} Edit Task"
    echo -e "  ${BOLD}4.${NC} Delete Task"
    echo -e "  ${BOLD}5.${NC} Mark Task as Completed"
    echo -e "  ${BOLD}6.${NC} Search Tasks"
    echo -e "  ${BOLD}7.${NC} Show Statistics"
    echo -e "  ${BOLD}0.${NC} Exit"
    echo -e "${CYAN}──────────────────────────────────${NC}"
}

# ============================================================
# main: Application entry point — main loop
# ============================================================
main() {
    init_file
    echo -e "${GREEN}Welcome to the To-Do List App!${NC}"

    local choice
    while true; do
        show_menu
        read -rp "Select an option [0-7]: " choice

        case "$choice" in
            1) add_task       ;;
            2) view_tasks     ;;
            3) edit_task      ;;
            4) delete_task    ;;
            5) mark_completed ;;
            6) search_tasks   ;;
            7) show_stats     ;;
            0)
                echo -e "\n${GREEN}Goodbye! Your tasks are saved in ${TASKS_FILE}.${NC}\n"
                exit 0
                ;;
            *)
                echo -e "${RED}[ERROR]${NC} Invalid option \"${choice}\". Please choose 0–7."
                ;;
        esac
    done
}

main
