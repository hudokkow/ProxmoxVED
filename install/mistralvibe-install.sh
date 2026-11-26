#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: h.udo (hudokkow)
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://github.com/mistralai/mistral-vibe

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

fetch_and_deploy_gh_release "ttyd" "tsl0922/ttyd" "singlefile" "latest" "/usr/local/bin" "ttyd.$(arch_resolve "x86_64" "aarch64")"

PYTHON_VERSION="3.14" setup_uv

msg_info "Installing Mistral Vibe"
UV_TOOL_BIN_DIR="/usr/local/bin" $STD uv tool install --python 3.14 mistral-vibe
get_latest_github_release "mistralai/mistral-vibe" >~/.mistralvibe
msg_ok "Installed Mistral Vibe"

msg_info "Creating Service"
cat <<EOF >/etc/systemd/system/mistralvibe-ttyd.service
[Unit]
Description=Mistral Vibe coding agent (browser terminal via ttyd)
Documentation=https://docs.mistral.ai/vibe/code/overview
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
WorkingDirectory=/root
ExecStart=/usr/local/bin/ttyd -W -T xterm-256color -i 0.0.0.0 -p 80 /usr/local/bin/vibe
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
systemctl enable -q --now mistralvibe-ttyd
msg_ok "Created Service"

motd_ssh
customize
cleanup_lxc
