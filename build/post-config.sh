#!/usr/bin/env bash
# build/post-config.sh
# Runs inside the extracted CyDev OS root filesystem (chroot).
# Configures identity, live session, services and cleanup.

set -euo pipefail

echo "cydev" > /etc/hostname
if grep -q '^127\.0\.1\.1' /etc/hosts 2>/dev/null; then
    sed -i 's/^127\.0\.1\.1.*/127.0.1.1 cydev/' /etc/hosts
else
    printf '127.0.1.1 cydev\n' >> /etc/hosts
fi

ln -sf /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
echo "Asia/Jakarta" > /etc/timezone

# Keep dnf usable after the base release version was rebranded.
install -d /etc/dnf/vars /etc/yum/vars
echo "44" > /etc/dnf/vars/releasever
echo "44" > /etc/yum/vars/releasever

# Live session: niri, not GNOME. livesys still creates the live user.
cat > /etc/sysconfig/livesys <<'EOF'
livesys_session="niri"
EOF

# livesys rewrites the hostname on every live boot; this hook re-applies the
# CyDev identity and keeps SDDM autologin into niri.
install -d /var/lib/livesys
cat > /var/lib/livesys/livesys-session-extra <<'EOF'
#!/bin/sh
hostnamectl set-hostname cydev 2>/dev/null || echo cydev > /etc/hostname

install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-cydev.conf <<'SDDM'
[Autologin]
User=liveuser
Session=niri
Relogin=false

[General]
DisplayServer=x11
HaltCommand=/usr/bin/systemctl poweroff
RebootCommand=/usr/bin/systemctl reboot
GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1

[Theme]
Current=echo-sddm
SDDM

if [ -d /home/liveuser ]; then
    cp -a /etc/skel/. /home/liveuser/ 2>/dev/null || true
    chown -R liveuser:liveuser /home/liveuser
    restorecon -RF /home/liveuser/ 2>/dev/null || true
fi
EOF
chmod 755 /var/lib/livesys/livesys-session-extra

install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-cydev.conf <<'EOF'
[Autologin]
User=liveuser
Session=niri
Relogin=false

[General]
DisplayServer=x11
HaltCommand=/usr/bin/systemctl poweroff
RebootCommand=/usr/bin/systemctl reboot
GreeterEnvironment=QML_XHR_ALLOW_FILE_READ=1

[Theme]
Current=echo-sddm
EOF

install -d /var/lib/AccountsService/users
cat > /var/lib/AccountsService/users/liveuser <<'EOF'
[User]
Language=en_US.UTF-8
XSession=niri
Session=niri
SystemAccount=false
EOF

install -d /etc/sudoers.d
echo "liveuser ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/90-cydev-live
chmod 440 /etc/sudoers.d/90-cydev-live

cat > /etc/profile.d/cydev-welcome.sh <<'EOF'
if [ -t 1 ] && [ -x /usr/local/bin/cy-welcome ]; then
    marker="/run/user/$(id -u)/cydev-welcome-shown"
    if [ ! -e "$marker" ]; then
        mkdir -p "$(dirname "$marker")" 2>/dev/null && : > "$marker" 2>/dev/null
        cy-welcome
    fi
fi
EOF
chmod 644 /etc/profile.d/cydev-welcome.sh

# Default terminal for tools that honour $TERMINAL.
grep -q '^TERMINAL=' /etc/environment 2>/dev/null || \
    printf 'TERMINAL=cool-retro-term\nEDITOR=nano\n' >> /etc/environment

cat > /usr/share/applications/cydev-menu.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=CyDev Toolbox
Comment=Cyber and network toolbox
Exec=cool-retro-term -e cydev-menu
Icon=utilities-terminal
Terminal=false
Categories=System;Security;
EOF

# Services and default target.
systemctl disable gdm >/dev/null 2>&1 || true
for svc in NetworkManager sddm; do
    systemctl enable "$svc" >/dev/null 2>&1 || true
done
systemctl set-default graphical.target >/dev/null 2>&1 || true

# Clean machine-specific state.
rm -f /etc/machine-id
touch /etc/machine-id
rm -f /var/lib/systemd/random-seed
rm -f /core*
rm -f /var/lib/rpm/__db*
rm -rf /var/cache/dnf/* /var/cache/yum/* /var/tmp/*
install -d /usr/share/backgrounds/cydev /usr/share/cydev

echo "CyDev OS post-configuration complete."
