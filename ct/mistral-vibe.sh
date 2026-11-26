#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/community-scripts/DevScripts/main"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")
# Copyright (c) 2021-2026 community-scripts ORG
# Author: h.udo (hudokkow)
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://github.com/mistralai/mistral-vibe

APP="Mistral Vibe"
var_tags="${var_tags:-ai;coding-agent;llm}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-2048}"
var_disk="${var_disk:-8}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_arm64="${var_arm64:-yes}"
var_unprivileged="${var_unprivileged:-1}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -x /usr/local/bin/vibe ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  if check_for_gh_release "mistralvibe" "mistralai/mistral-vibe"; then
    msg_info "Stopping Service"
    systemctl stop mistralvibe-ttyd
    msg_ok "Stopped Service"

    msg_info "Updating Mistral Vibe"
    UV_TOOL_BIN_DIR="/usr/local/bin" $STD uv tool upgrade mistral-vibe
    get_latest_github_release "mistralai/mistral-vibe" >~/.mistralvibe
    msg_ok "Updated Mistral Vibe"

    msg_info "Starting Service"
    systemctl start mistralvibe-ttyd
    msg_ok "Started Service"
    msg_ok "Updated successfully!"
  fi
  exit
}

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access the coding agent in your browser using:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}${CL}"
