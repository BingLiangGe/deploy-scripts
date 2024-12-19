#!/bin/bash
source /etc/profile
[ -e $HOME/.bashrc ] && source $HOME/.bashrc
[ -e $HOME/.bash_profile ] && source $HOME/.bash_profile

BASE_DIR=$HOME/app

declare -A services=(
  ["$BASE_DIR/translator/admin/translator-admin.jar"]="30331"
  ["$BASE_DIR/translator/api/translator-api.jar"]="30332"
  ["$BASE_DIR/translator/auth/translator-auth.jar"]="30333"
  ["$BASE_DIR/translator/gateway/translator-gateway.jar"]="30330"
  ["$BASE_DIR/translator/ws-gateway/translator-ws-gateway.jar"]="30335"
  ["$BASE_DIR/translator/ws-gateway-cluster1/translator-ws-gateway-cluster1.jar"]="30337"
  ["$BASE_DIR/aispeak/ai-smart-app-api.jar"]="7001"
  ["$BASE_DIR/trans/config/acheng-config.jar"]="8888"
  ["$BASE_DIR/trans/eureka/acheng-eureka.jar"]="8761"
  ["$BASE_DIR/trans/admin/acheng-admin.jar"]="4500"
  ["$BASE_DIR/trans/device-biz/device-biz.jar"]="5888"
  ["$BASE_DIR/trans/region-biz/region-biz.jar"]="5999"
  ["$BASE_DIR/trans/system-biz/system-biz.jar"]="4000"
  ["$BASE_DIR/trans/trans-biz/trans-biz.jar"]="5666"
  ["$BASE_DIR/trans/user-biz/user-biz.jar"]="5000"
)

# max wait seconds
MAX_START_WAIT=60
function wait_alive() {
  local jar_name=$1
  local port=$2
  for ((i = 1; i <= MAX_START_WAIT; i++)); do
    # check port
    if nc -z localhost "$port"; then
      echo "$(date +"%Y-%m-%d %H:%M:%S") Port [$port] is now accessible. Service [$jar_name] started successfully."
      exit 0
    else
      echo "$(date +"%Y-%m-%d %H:%M:%S") Waiting for port [$port] to become accessible... ($i/$MAX_START_WAIT)"
    fi
    sleep 1
  done
}

for jar_path in "${!services[@]}"; do
  if [ -f "$jar_path" ]; then
    jar_name="$(basename "$jar_path")"
    # shellcheck disable=SC2009
    pid=$(ps -ef|grep "$jar_name"|grep -v grep|awk '{print $2}')
    if [ -z "$pid" ]; then
      echo "$(date +"%Y-%m-%d %H:%M:%S") [$jar_name] is not available, restart now."
      cd "$(dirname "$jar_path")" && start.sh start $jar_name
      # wait service alive
      port=${services[$jar_path]}
      if [ "$port" != "" ]; then
        wait_alive "$jar_name" "$port"
      else
        echo "$(date +"%Y-%m-%d %H:%M:%S") Service [$jar_name] started successfully."
        sleep 1
      fi
    fi
  fi
done