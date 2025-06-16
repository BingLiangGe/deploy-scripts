#!/bin/bash
source /etc/profile

# 微软语音SDK库
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/usr/local/lib64:$HOME/speechsdk/lib/x64

# 定义启动jar公共环境变量
export SPRING_PROFILES_ACTIVE=prod