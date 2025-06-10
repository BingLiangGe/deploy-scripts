#!/bin/bash
# 区域
region=${1:-eastasia}
# 测试文本
text=${2:-今天约吗？我知道有一家很好玩的密室逃脱}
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

function getToken() {
    local _secret=${regions[$region]}
    curl -sS -X POST \
        -H "Ocp-Apim-Subscription-Key: $_secret" \
        -H "Content-length: 0" \
        "https://$region.api.cognitive.microsoft.com/sts/v1.0/issueToken"
}

function tts() {
    local _token=$1
    local _count=$2
    curl -sS -w "$_count 微软TTS ==> 总耗时: %{time_total}, DNS解析: %{time_namelookup}, 建立连接: %{time_connect}, 响应码: %{http_code}\n" -X POST \
        -H "Content-Type: application/ssml+xml" \
        -H "X-Microsoft-OutputFormat: riff-24khz-16bit-mono-pcm" \
        -H "Authorization: Bearer $_token" \
        -d """
          <speak version=\"1.0\" xml:lang=\"zh-CN\">
              <voice name=\"zh-CN-YunxiNeural\" xml:gender=\"2\">$text</voice>
          </speak>
        """ \
        "https://$region.tts.speech.microsoft.com/cognitiveservices/v1" \
        -o /dev/null
}

echo -e "微软测试脚本, 耗时统计单位为秒\nregion: $region\ntext: $text\n"

token=$(getToken)
count=1
while (($count <= $loop_count)); do
  if [ $async == 1 ]; then
    tts $token $count &
  else
    tts $token $count
  fi
  ((count++))
done
