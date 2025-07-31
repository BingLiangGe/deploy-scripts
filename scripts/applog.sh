#!/bin/bash

if ! [ -x "$(command -v fzf)" ]; then
  sudo apt-get install -y fzf
fi

BASE_DIR=$HOME/logs

declare -A app_logs
declare -a entries=()

for cid in $(docker ps -aq); do
  output=$(docker inspect "$cid" | jq -r '
    .[0] as $c |
    $c.Mounts[]?
    | select(.Source | startswith("/root/logs"))
    | "\($c.Name[1:])|\(.Source)"')

  while IFS='|' read -r name path; do
    if [[ -n "$name" && -n "$path" ]]; then
      # 只在第一次出现时记录顺序
      if [[ -z "${app_logs[$name]}" ]]; then
        entries+=("$name")
      fi
      app_logs["$name"]="$path"
    fi
  done <<< "$output"
done

if [[ ${#entries[@]} -eq 0 ]]; then
  echo "❌ 没有发现挂载 /root/logs 的容器。"
  exit 1
fi

# 按顺序打印
for name in "${entries[@]}"; do
  echo "$name => ${app_logs[$name]}"
done

# 用 fzf 选择容器名
selected_app=$(for name in "${entries[@]}"; do
  printf "%-30s %s\n" "$name" "${log_map[$name]}"
done | fzf \
   --prompt="选择容器查看日志 ▶ " \
   --border \
   --layout=reverse \
   --info=inline
)

# 如果选择了容器名
if [[ -n "$selected_app" ]]; then
  container_name=$(awk '{print $1}' <<< "$selected_app")
  log_path="${app_logs[$container_name]}"

  echo "📦 容器名：$container_name"
  echo "📁 日志路径：$log_path"

  log_file="$log_path/debug.log"

  # 如果日志文件存在，则 tail 查看
  if [[ -f "$log_file" ]]; then
    echo "📖 正在 tail -300f $log_file ..."
    tail -n 300 -f "$log_file"
  else
    echo "⚠️ 找不到 $log_file，列出目录内容："
    ls -l "$log_path"
  fi
fi
