#!/bin/bash

echo "=== Step 1: Creating User ==="
# Check if user exists
if id "sak" &>/dev/null; then
    echo "[INFO] User 'sak' already exists."
else
    sudo useradd -m -s /bin/bash sak
    echo "sak:1234" | sudo chpasswd
fi
clear
echo "=== Step 2: Granting Passwordless Sudo ==="
# Add user to sudo group
sudo usermod -aG sudo sak
# Add to visudo with NOPASSWD
if ! sudo grep -q "^sak ALL=(ALL) NOPASSWD: ALL" /etc/sudoers; then
    echo "sak ALL=(ALL) NOPASSWD: ALL" | sudo tee -a /etc/sudoers > /dev/null
    # echo "[OK] Added passwordless sudo for user 'sak'."
else
    echo "[INFO] Entry already present in /etc/sudoers."
fi
clear
echo "=== Step 3: SSH Configuration (Main File) ==="
sudo sed -i 's/^#\?\(PermitRootLogin\).*/\1 prohibit-password/' /etc/ssh/sshd_config
sudo sed -i 's/^#\?\(PubkeyAuthentication\).*/\1 yes/' /etc/ssh/sshd_config
sudo sed -i 's/^#\?\(PasswordAuthentication\).*/\1 yes/' /etc/ssh/sshd_config

echo "=== Step 4: SSH Configuration (Cloud Init Override) ==="
# Ensure the cloud-init override file exists and is writable
CLOUD_CFG="/etc/ssh/sshd_config.d/50-cloud-init.conf"
if [ -f "$CLOUD_CFG" ]; then
    sudo sed -i 's/^#\?\(PasswordAuthentication\).*/\1 yes/' "$CLOUD_CFG"
    if ! grep -q "^PasswordAuthentication" "$CLOUD_CFG"; then
        echo "PasswordAuthentication yes" | sudo tee -a "$CLOUD_CFG" > /dev/null
    fi
else
    echo "PasswordAuthentication yes" | sudo tee "$CLOUD_CFG" > /dev/null
fi
echo "[OK] SSH override config updated."
clear
echo "=== Step 5: Restarting SSH ==="
sudo systemctl restart ssh
echo "[OK] SSH service restarted."

echo -e "\n✅ DONE. ======================"
clear