#!/bin/bash

# Exit immediately if a command fails or an undefined variable is used
set -euo pipefail

# Check for root privileges
if [[ $EUID -ne 0 ]]; then
   echo "Error: This script must be run as root. Try running it with 'sudo'." 
   exit 1
fi


# Define the selection function
function prompt_multi_select() {
    local prompt="$1"
    shift
    local options=("$@")
    
    printf "%b\n" "$prompt" >&2
    for i in "${!options[@]}"; do
        printf "  %d) %s\n" "$((i+1))" "${options[$i]}" >&2
    done
    printf "  A) Select ALL\n\n" >&2 # Added the "All" option

    local selected_indices
    read -p "Enter numbers (space-separated), 'A' for all, or Enter to skip: " selected_indices
    
    local results=()
    
    # Check if the user selected 'A' or 'a'
    if [[ "$selected_indices" =~ ^[Aa]$ ]]; then
        results=("${options[@]}")
    else
        for idx in $selected_indices; do
            if [[ "$idx" =~ ^[0-9]+$ ]] && (( idx >= 1 && idx <= ${#options[@]} )); then
                results+=("${options[$((idx-1))]}")
            fi
        done
    fi
    
    echo "${results[@]}"
}

# Define your list of available packages
AVAILABLE_PACKAGES=("openssh-server" "curl" "git" "ufw" "htop" "nginx" "apache2" "fail2ban")

# Prompt the user and capture their selection
SELECTED_PKGS_STR=$(prompt_multi_select "📦 Select PACKAGES to install:" "${AVAILABLE_PACKAGES[@]}")

# Convert the space-separated string back into a usable Bash array named PACKAGES
read -r -a PACKAGES <<< "$SELECTED_PKGS_STR"

# Check if the array is not empty
if [ ${#PACKAGES[@]} -gt 0 ]; then
    echo "🛠️ Installing selected packages: ${PACKAGES[*]}"
    
    # Run the installation using the array
    apt-get update
    apt-get install -y "${PACKAGES[@]}"
    
    echo "✅ Successfully installed ${#PACKAGES[@]} packages."
else
    echo "⚠️ No packages were selected. Skipping installation."
fi


echo "⚙️ Configuring installed packages..."

for pkg in "${PACKAGES[@]}"; do
    # Define the path to the potential config file
    config_file="configs/${pkg}.sh"
    
    # Check if a specific file exists for this package
    if [[ -f "$config_file" ]]; then
        echo "   Running configuration for: $pkg"
        
        # Make sure it's executable and run it
        chmod +x "$config_file"
        ./"$config_file"
        
        echo "   ✅ $pkg configured successfully."
    else
        echo "   ℹ️ No custom config file found for $pkg. Skipping."
    fi
done
