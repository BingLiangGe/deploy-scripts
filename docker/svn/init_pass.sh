#!/bin/bash

# 启动后打开管理后台页面进行配置：http://svn-server:3080/svnadmin

# https://github.com/elleFlorio/svn-docker/issues/31

# Subversion 授权文件: /etc/subversion/subversion-access-control
# 用户身份验证文件 (SVNUserFile): /etc/subversion/passwd
# 代码仓库的父目录 (SVNParentPath): /home/svn
# 'svn.exe' 或 'svn'可执行文件：/usr/bin/svn
# 'svnadmin.exe' 或 'svnadmin' 可执行文件：: /usr/bin/svnadmin

docker exec -t svn-server htpasswd -cb /etc/subversion/passwd admin Hzh2025@

touch svn_config/subversion-access-control
chmod -R 777 svn_config
