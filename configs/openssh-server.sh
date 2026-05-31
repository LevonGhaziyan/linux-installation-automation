#!/bin/bash
set -euo pipefail

# Generate secure random port
NEW_SSH_PORT=$(shuf -i 49152-65535 -n 1)
echo "$NEW_SSH_PORT" > /tmp/ssh_port

# UI Lines for readability
echo "=================================================="
echo "🔒  CONFIGURING: OpenSSH Server"
echo "=================================================="

echo " -> Generating random secure port..."
echo "    [SUCCESS] New port assigned: $NEW_SSH_PORT"
echo "--------------------------------------------------"

echo " -> Backing up configuration files..."
SSH_CONFIG="/etc/ssh/sshd_config"
if [ ! -f "${SSH_CONFIG}.bak" ]; then
    cp "$SSH_CONFIG" "${SSH_CONFIG}.bak"
    echo "    [SUCCESS] Backup created at ${SSH_CONFIG}.bak"
else
    echo "    [INFO] Backup already exists."
fi
echo "--------------------------------------------------"

echo " -> Applying security hardening rules..."
# Change default Port
if grep -q "^#\?Port" "$SSH_CONFIG"; then
    sed -i "s/^#\?Port.*/Port $NEW_SSH_PORT/" "$SSH_CONFIG"
else
    echo "Port $NEW_SSH_PORT" >> "$SSH_CONFIG"
fi
# Disable weak vectors
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' "$SSH_CONFIG"
sed -i 's/^#\?PermitEmptyPasswords.*/PermitEmptyPasswords no/' "$SSH_CONFIG"
echo "    [SUCCESS] Configuration options updated."
echo "--------------------------------------------------"

echo " -> Restarting SSH service..."
systemctl enable ssh > /dev/null
systemctl restart ssh > /dev/null
echo "    [SUCCESS] SSH daemon is running on port $NEW_SSH_PORT"

echo "=================================================="
echo "✅  SSH CONFIGURATION COMPLETE"
echo "=================================================="
printf "\n"
