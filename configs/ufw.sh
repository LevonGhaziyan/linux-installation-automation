#!/bin/bash
set -euo pipefail

# Read the generated port
if [ -f /tmp/ssh_port ]; then
    NEW_SSH_PORT=$(cat /tmp/ssh_port)
else
    NEW_SSH_PORT="22"
fi

echo "=================================================="
echo "🛡️   CONFIGURING: UFW Firewall"
echo "=================================================="

echo " -> Resetting firewall to factory defaults..."
ufw --force reset > /dev/null
echo "    [SUCCESS] Old rules wiped cleanly."
echo "--------------------------------------------------"

echo " -> Setting global traffic policies..."
ufw default deny incoming > /dev/null
ufw default allow outgoing > /dev/null
echo "    [SUCCESS] Policy: Block Incoming / Allow Outgoing"
echo "--------------------------------------------------"

echo " -> Opening essential ports..."
ufw allow ${NEW_SSH_PORT}/tcp > /dev/null
echo "    [SUCCESS] Dynamic SSH access granted on port: $NEW_SSH_PORT"
echo "--------------------------------------------------"

echo " -> Activating firewall service..."
ufw --force enable > /dev/null
echo "    [SUCCESS] UFW engine is armed and active."

# Cleanup the temp file safely
rm -f /tmp/ssh_port

echo "=================================================="
echo "✅  FIREWALL CONFIGURATION COMPLETE"
echo "=================================================="
printf "\n"
