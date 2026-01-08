#!/bin/zsh

CONFIG_FILE="$HOME/projects/projects-app/projects.csv"

add_project() {
    # Verify there is a .Rproj or .code-workspace file in the current directory,
    # identify the project name based on the file found,
    # show the info to the user for confirmation, and append to the CSV file if confirmed.
    local current_dir=$(pwd)
    
    # Check whether a .Rproj file exists
    local rproj_file=$(ls *.Rproj 2>/dev/null | head -n 1)
    # If yes, set project name and type
    if [ -n "$rproj_file" ]; then
        local project_name="${rproj_file%.Rproj}"
        local project_type="rstudio"

        echo "Found RStudio project file: $rproj_file"
        
        # Confirm with user
        echo "Add project '$project_name' ('$project_type') located at '$current_dir' to projects list? (y/n)"
        read -r confirmation
        if [[ "$confirmation" == "y" || "$confirmation" == "Y" ]]; then
            echo "$project_name,$current_dir,$project_type" >> "$CONFIG_FILE"
            echo "Project added."
        else
            echo "Project not added."
        fi
    fi
    
    # Check whether a .code-workspace file exists
    local vscode_file=$(ls *.code-workspace 2>/dev/null | head -n 1)
    # If yes, identify project name and type
    if [ -n "$vscode_file" ]; then
        local project_name="${vscode_file%.code-workspace}"
        local project_type="vscode"

        echo "Found VSCode workspace file: $vscode_file"
        echo "Project Name: $project_name"

        # Confirm with user
        echo "Add project '$project_name' ('$project_type') located at '$current_dir' to projects list? (y/n)"
        read -r confirmation
        if [[ "$confirmation" == "y" || "$confirmation" == "Y" ]]; then
            echo "$project_name,$current_dir,$project_type" >> "$CONFIG_FILE"
            echo "Project added."
        else
            echo "Project not added."
        fi
    fi
}

open_project() {
    local project_name=$1
    
    if [ ! -f "$CONFIG_FILE" ]; then
        echo "Config file not found: $CONFIG_FILE"
        exit 1
    fi
    
    local project_info=$(tail -n +2 "$CONFIG_FILE" | grep "^$project_name,")
    
    if [ -z "$project_info" ]; then
        echo "Project not found: $project_name"
        exit 1
    fi
    
    local name=$(echo "$project_info" | cut -d',' -f1)
    local directory=$(echo "$project_info" | cut -d',' -f2)
    local type=$(echo "$project_info" | cut -d',' -f3)
    
    if [ ! -d "$directory" ]; then
        echo "Directory not found: $directory"
        exit 1
    fi
    
    case "$type" in
        vscode)
            code "$directory/$project_name.code-workspace"
            ;;
        rstudio)
            open -a RStudio "$directory/$project_name.Rproj"
            ;;
        *)
            echo "Unknown project type: $type"
            exit 1
            ;;
    esac
}

list_projects() {
    if [ ! -f "$CONFIG_FILE" ]; then
        echo "Config file not found: $CONFIG_FILE"
        exit 1
    fi
    
    echo "Available projects:"
    tail -n +2 "$CONFIG_FILE" | awk -F',' '{printf "  %-20s %s (%s)\n", $1, $2, $3}'
}

# Main command logic
case "$1" in
    "")
        echo "Usage: project add | project (open) <project-name> | project list"
        ;;
    add)
        add_project
        ;;
    list|ls)
        list_projects
        ;;
    open)
        if [ -z "$2" ]; then
            echo "Please provide a project name to open."
            exit 1
        fi
        open_project "$2"
        ;;
    *)
        open_project "$1"
        ;;
esac