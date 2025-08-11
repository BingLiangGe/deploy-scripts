#!/bin/bash

if ! [ -x "$(command -v jq)" ]; then
  sudo apt-get install -y jq
fi

show_menu() {
    echo "请选择一个选项："
    echo "1) 查询当前ws在线数"
    echo "2) 查询指定在线设备"
    echo "3) 查询全部在线设备"
    echo "4) 查询指定在线缓存"
    echo "5) 查询全部在线缓存"
    echo "6) 清理指定在线缓存"
    echo "7) 清理全部在线缓存"
    echo "q/Q) 退出"
    read -p "请输入你的选择: " choice
    echo -e "\n"

    case "$choice" in
        1)
            docker exec -i translator-ws-gateway curl -s "localhost:8080/test/sessionCount"
            ;;
        2)
            read -p "请输入设备号）: " tag
            docker exec -i translator-ws-gateway curl -s "localhost:8080/test/session?tag=$tag" | jq .
            ;;
        3)
            docker exec -i translator-ws-gateway curl -s "localhost:8080/test/session" | jq .
            ;;
        4)
            read -p "请输入设备号）: " tag
            docker exec -i translator-ws-gateway curl -s "localhost:8080/test/onlineCache?tag=$tag" | jq .
            ;;
        5)
            docker exec -i translator-ws-gateway curl -s "localhost:8080/test/onlineCache" | jq .
            ;;
        6)
            read -p "请输入设备号）: " tag
            docker exec -i translator-ws-gateway curl -s "localhost:8080/test/onlineCache?tag=$tag&delete=true"
            ;;
        7)
            docker exec -i translator-ws-gateway curl -s "localhost:8080/test/onlineCache?delete=true"
            ;;
        q|Q)
            echo "已退出。"
            exit 0
            ;;
        *)
            echo "无效输入，请重试。"
            show_menu
            ;;
    esac
}

show_menu
