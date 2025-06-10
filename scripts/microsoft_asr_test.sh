#!/bin/bash
# 区域
region=${1:-eastasia}
# 测试文本
file_path=./test_asr.pcm
# 循环次数
loop_count=100
# 是否异步
async=1

declare -A regions=(
  # 东亚
  ["eastasia"]="b4feee7b4a524749b5c2699ff089b5e1"
  # 日本东
  ["japaneast"]="98b614ae6c4c4032942ca94496e6038c"
  # 美国东
  ["eastus"]="d7d47bb393944f6e9c5de40332352bd5"
  # 澳大利亚东
  ["australiaeast"]="b738ec7deb8f4387b3cd2152fe1fc76d"
)

function asr() {
    local _key=$1
    local _count=$2
    curl -sS -w "$_count 微软ASR ==> 总耗时: %{time_total}, DNS解析: %{time_namelookup}, 建立连接: %{time_connect}, 响应码: %{http_code}\n" -X POST \
        -H "Ocp-Apim-Subscription-Key: $_key" \
        -H "Content-Type: application/octet-stream" \
        --data-binary @$file_path \
        "https://$region.stt.speech.microsoft.com/speech/recognition/conversation/cognitiveservices/v1?language=zh-CN" \
        -o /dev/null
}

echo -e "微软测试脚本, 耗时统计单位为秒\nregion: $region\n"

count=1
while (($count <= $loop_count)); do
  if [ $async == 1 ]; then
    asr ${regions[$region]} $count &
  else
    asr ${regions[$region]} $count
  fi
  ((count++))
done

wait
