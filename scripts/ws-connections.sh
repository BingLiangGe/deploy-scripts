#!/bin/bash

while true; do
  prod_106=`netstat -anp | grep '127.0.0.1:30336' | grep ESTABLISHED | wc -l`
  t_master=`netstat -anp | grep '172.31.30.189:30336' | grep ESTABLISHED | wc -l`

  echo "$(date '+%Y-%m-%d %H:%M:%S') - 当前ws连接数 -> prod_hk_106: $prod_106, t_master: $t_master"
  sleep 1
done
