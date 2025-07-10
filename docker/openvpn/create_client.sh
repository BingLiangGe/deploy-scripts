#!/bin/bash

client=$1

if [ -z "$client" ]; then
  echo "客户端名字不为空"
  exit 1
fi

# 生成客户端配置
docker exec -it openvpn easyrsa build-client-full $client

# Enter PEM pass phrase: 输入客户端密码
# Enter pass phrase for /etc/openvpn/pki/private/ca.key: 输入 123456

# 导出客户端配置
docker exec -it openvpn ovpn_getclient $client > $client.ovpn
