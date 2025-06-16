#!/bin/bash
# shellcheck disable=SC2155

# 阿里云Maven私服配置
REPO_USERNAME="66cd3eb183d62ab44f4dfee9"
REPO_PASSWORD="OrMAkR-qeyyk"
REPO_URL="https://packages.aliyun.com/66cd401f737cccb979d4af72/maven/repo"

# 从仓库下载jar
function download_repo_jar() {
  local groupId=$(echo $1 | tr '.' '/')
  local artifactId=$2
  local version=$3
  local output_filename=$4
  local download_filename=""
  if [[ "$version" =~ SNAPSHOT$ ]]; then

    # 定义最大重试次数和重试间隔
    local max_retries=3
    local retry_interval=5 # 秒
    # 初始化重试计数器
    local retry_count=0

    while true; do
      version_name=$(curl -k -s -u $REPO_USERNAME:$REPO_PASSWORD $REPO_URL/$groupId/$artifactId/$version/maven-metadata.xml | grep '<value>'| awk -F'[<>]' '{print $3}' | sort -r | head -n 1)
      if [ "$version_name" == "" ]; then
        echo "Resolve snapshot version empty"
        # 判断是否达到了最大重试次数
        if (( retry_count < max_retries )); then
            # 增加重试计数器
            ((retry_count++))

            # 等待一段时间后重试
            echo "Retrying in $retry_interval seconds..."
            sleep $retry_interval
        else
            echo "Maximum number of retries reached."
            return 1;
        fi
      else
        break
      fi
    done

    download_filename="${artifactId}-${version_name}.jar"
  else
    download_filename=$artifactId-$version.jar
  fi

  echo "Alias download_filename: $download_filename, downloading..."

  #curl -o $output_filename -u $REPO_USERNAME:$REPO_PASSWORD $REPO_URL/$groupId/$artifactId/$version/$download_filename
  wget --user=$REPO_USERNAME --password=$REPO_PASSWORD --no-check-certificate \
          --timeout=30 --tries=5 \
          -O $output_filename $REPO_URL/$groupId/$artifactId/$version/$download_filename

  if [ $? -eq "0" ]; then
    echo "Download success"
  fi
  return $?
}