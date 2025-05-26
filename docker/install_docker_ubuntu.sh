#!/bin/bash
# shellcheck disable=SC2046

# 设置docker数据存储位置
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json <<-'EOF'
{
  "data-root": "/mnt/docker/.data"
}
EOF

# 更新包索引
sudo apt-get update
# 安装必要的依赖包
sudo apt-get install -y apt-transport-https ca-certificates curl software-properties-common
# 添加Docker的官方GPG密钥
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
# 设置稳定版仓库
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs 2>/dev/null) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
# 更新APT包索引
sudo apt-get update
# 安装Docker CE
sudo apt-get install -y docker-ce
# 验证安装
sudo systemctl status docker
# 可选：启动和启用Docker服务
sudo systemctl enable docker

# 安装docker-compose
sudo curl -L "https://github.com/docker/compose/releases/download/$(curl -s https://api.github.com/repos/docker/compose/releases/latest \
  | grep -Po '"tag_name": "\K.*\d')/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
# 授权docker-compose可执行权限
sudo chmod +x /usr/local/bin/docker-compose
