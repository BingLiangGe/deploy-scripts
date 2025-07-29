#!/bin/bash

echo "==》开始刷新 translator-admin 语言缓存"
docker exec -it translator-admin curl -s localhost:8080/open/api/monitor/reloadCacheDbInit
echo -e "\n"

echo "==》开始刷新 translator-ws-gateway 语言缓存"
docker exec -it translator-ws-gateway curl -s localhost:8080/cache/refresh
echo -e "\n"
