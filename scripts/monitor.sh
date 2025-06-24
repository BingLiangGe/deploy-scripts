#!/bin/bash

# 打印表头（只打印一次）
echo "PID      USER       %CPU     RAM        VM          JAR"

# 无限循环，每秒刷新一次
while true; do
    # 清屏以实现刷新效果（可选）
    clear

    # 再次打印表头
    echo "PID      USER       %CPU     RAM        VM          JAR"

    # 获取 Java 进程信息，并按 CPU 和内存排序
    ps -C java -o pid,user,%cpu,rss,vsz,cmd | awk '
    NR>1 {
        ram_mb=int($4/1024);
        vm_mb=int($5/1024);
        jar="N/A";
        for (i=6; i<=NF; i++) {
            if ($i ~ /\.jar$/) {
                jar=$i;
                break
            }
        }
        printf "%-8s %-10s %-8s %-10s %-12s %-30s\n", $1, $2, $3 "%", ram_mb "MB", vm_mb "MB", jar
    }' | sort -k3,3nr -k4,4nr

    # 每秒刷新一次
    sleep 1
done
