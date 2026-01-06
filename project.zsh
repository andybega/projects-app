#!/bin/zsh

CONFIG_FILE="$HOME/projects/projects-app/projects.csv"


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
    list|ls)
        list_projects
        ;;
    "")
        echo "Usage: project <project-name> | project list"
        ;;
    *)
        open_project "$1"
        ;;
esac