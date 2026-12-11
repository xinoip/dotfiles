#!/bin/sh

set -eu

# Reset everything:
sudo ufw --force reset

# Default policies:
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed

# Allow ssh (rate limited):
sudo ufw limit 14531/tcp comment 'ssh'

# Allow docker containers to reach out:
sudo ufw route allow from 10.240.0.0/16 comment 'docker egress'

# Allow libvirt NAT networks (dev-lan is isolated, no rules needed):
sudo ufw route allow in on virbr1 comment 'libvirt dev-wan'

# Allow DHCP and DNS from dev-wan VMs:
sudo ufw allow in on virbr1 to any port 67 proto udp comment 'libvirt dhcp'
sudo ufw allow in on virbr1 to any port 53 comment 'libvirt dns'

# Allow iperf3 from dev-wan VMs:
sudo ufw allow in on virbr1 to 10.77.20.1 port 5201 proto tcp comment 'iperf3'

# Example custom port:
# sudo ufw route allow proto tcp from 192.168.8.0/24 to 10.240.0.0/16 port 5432 comment 'postgres'

# Keep docker/libvirt bridges off the tailscale exit node (table 52), while
# tailscale still tunnels the physical LAN. Runs on every ufw start (boot):
sudo tee /etc/ufw/before.init >/dev/null <<'EOF'
#!/bin/sh

# Managed by ufw-rules.sh, edits will be overwritten.
set -e

case "$1" in
start)
	for net in 10.240.0.0/16 10.77.20.0/24; do
		ip rule del to "$net" lookup main priority 5200 2>/dev/null || true
		ip rule add to "$net" lookup main priority 5200
	done
	;;
esac
EOF
sudo chmod 750 /etc/ufw/before.init

sudo ufw --force enable

# Enable ufw service:
if [ -d /etc/sv/ufw ] && [ ! -e /var/service/ufw ]; then
	sudo ln -s /etc/sv/ufw /var/service/
fi

# Disable libvirt default network (only dev-wan and dev-lan are used):
if command -v virsh >/dev/null && sudo virsh net-info default >/dev/null 2>&1; then
	sudo virsh net-autostart default --disable
	if sudo virsh net-info default | grep -q '^Active:.*yes'; then
		sudo virsh net-destroy default
	fi
fi

sudo /etc/ufw/before.init start
sudo ufw status verbose
