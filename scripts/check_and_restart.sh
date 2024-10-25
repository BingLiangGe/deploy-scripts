#!/bin/bash

declare -A services=(
  ["/data/app/translator/admin/translator-admin.jar"]="30331"
  ["/data/app/translator/api/translator-api.jar"]="30332"
  ["/data/app/translator/auth/translator-auth.jar"]="30333"
  ["/data/app/translator/gateway/translator-gateway.jar"]="30330"
  ["/data/app/translator/ws-gateway/translator-ws-gateway.jar"]="30335"
  ["/data/app/aispeak/ai-smart-app-api.jar"]="7001"
  ["/data/app/trans/config/acheng-config.jar"]="8888"
  ["/data/app/trans/eureka/acheng-eureka.jar"]="8761"
  ["/data/app/trans/admin/acheng-admin.jar"]="4500"
  ["/data/app/trans/device-biz/device-biz.jar"]="5888"
  ["/data/app/trans/region-biz/region-biz.jar"]="5999"
  ["/data/app/trans/system-biz/system-biz.jar"]="4000"
  ["/data/app/trans/trans-biz/trans-biz.jar"]="5666"
  ["/data/app/trans/user-biz/user-biz.jar"]="5000"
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
      cd "$(dirname "$jar_path")" && ./start.sh start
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