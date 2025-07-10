#!/bin/bash

client=$1

if [ -z "$client" ]; then
  echo "客户端名字不为空"
  exit 1
fi

docker exec -it openvpn ovpn_revokeclient $client remove
