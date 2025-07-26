#!/bin/bash

if ! [ -x "$(command -v jq)" ]; then
  sudo apt-get install -y jq
fi

base_url=http://test.transadmin.szyunjizn.top
auth_payload='
{"appId":10007,"tag":"MIKE123456","scene":"WEB","salt":1753513783542,"sign":"951d2df2d04d1b2be1d73e02d6e67c03"}
'
ws_payload='
{"action":"SATS","asrFormat":"opus","auto":1,"businessType":"TALK_TRANS","detectMode":2,"flag":"START","flow":1,"from":122,"seq":"SATS|MIKE123456|1753514517741","sound":2,"to":26,"ttEnable":1,"ttsEnable":1,"ttsFormat":"mp3"}
'
AUDIO_FILE="audio.pcm"               # 替换为你的音频文件
CHUNK_SIZE=40
DELAY=0.02

# 鉴权
function auth() {
    auth_response=$(curl -s -X POST -H "Content-Type: application/json" \
              -H "tokenVersion: 1" \
              -d $auth_payload $base_url/auth/sdk/sign
    )
    exit_code=$?
    if [[ $exit_code -ne 0 || "$auth_response" != *"token"* ]]; then
      echo -e "鉴权失败：\n$auth_response"
      exit $exit_code
    fi
    echo $auth_response | jq -r ".data.funcToken.token"
}

token=$(auth)
ws_url="$(echo $base_url | sed -E 's/^http:/ws:/; s/^https:/wss:/')/ws?tokenVersion=1&token=$token"

# 创建两个 FIFO 管道
FIFO_IN=$(mktemp -u)
FIFO_OUT=$(mktemp -u)
mkfifo "$FIFO_IN"
mkfifo "$FIFO_OUT"

# 启动 websocat，并在后台写入数据
#(
#  # 先发送一条文本消息
#  echo "$ws_payload"
#
#  # 然后读取音频文件，每次发送 40 字节
#  exec 3< "$AUDIO_FILE"
#  while true; do
#    chunk=$(dd bs=$CHUNK_SIZE count=1 iflag=fullblock 2>/dev/null <&3)
#    if [ -z "$chunk" ]; then
#      break
#    fi
#    printf '%s' "$chunk"
#    sleep $DELAY
#  done
#  exec 3<&-
#) | websocat --binary $ws_url --text --output "$FIFO" &

websocat --binary "$ws_url" --binary < "$FIFO_IN" > "$FIFO_OUT" &
WSS_PID=$!

# ========== 启动后台监听任务（先启动）==========
(
  while true; do
    # 读取服务器消息
    message=$(head -c 1024 "$FIFO_OUT" 2>/dev/null)
    if [[ $? -ne 0 || -z "$message" ]]; then
      echo "Connection closed by server."
      kill $WSS_PID &>/dev/null
      exit 1
    fi

    echo "Received: $message"

    if [[ "$line" == *"建立连接成功"* ]]; then
      echo "111"
    fi

#    if [[ "$message" == *"END"* ]]; then
#      echo "Received 'END', sending 'end' and exiting..."
#      echo -ne 'end' > "$FIFO_IN"
#      kill $WSS_PID &>/dev/null
#      exit 0
#    fi
  done
) &
LISTEN_PID=$!

sleep 10
kill -9 $LISTEN_PID $WSS_PID
rm -f $FIFO_IN $FIFO_OUT
#echo "WSS_PID=$WSS_PID"
## 监听服务器返回的消息
#tail -f "$FIFO" | while IFS= read -r line; do
#  echo "Received: $line"
#  if [[ "$line" == *"建立连接成功"* ]]; then
#    echo "Sending 'end'"
#    echo "end" > /proc/$WSS_PID/fd/0  # 向 websocat 输入端发送 end
##    kill $WSS_PID
##    exit 0
#  fi
#done

# 等待结束
#wait $WSS_PID 2>/dev/null
# 清理
#rm -f "$FIFO"
