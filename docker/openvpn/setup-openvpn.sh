#!/bin/bash

# === 参数设置 ===
VPN_DOMAIN="ddns.hezehai.com"
VPN_PROTO="udp"
VPN_PORT="1194"
VPN_SUBNET="192.168.255.0/24"
INTERNAL_ROUTE="192.168.0.0/24"
OVPN_DATA="./data"
NET_IFACE=$(ip route get 1.1.1.1 | awk '{print $5; exit}')

# === 步骤 1: 创建数据目录 ===
mkdir $OVPN_DATA

# === 步骤 2: 初始化配置（开启 NAT 和路由推送） ===
docker run -v $OVPN_DATA:/etc/openvpn --rm kylemanna/openvpn \
  ovpn_genconfig \
  -u ${VPN_PROTO}://${VPN_DOMAIN}:${VPN_PORT} \
  -N

# === 步骤 3: 初始化 PKI（自动输入即可） ===
docker run -v $OVPN_DATA:/etc/openvpn --rm -it kylemanna/openvpn ovpn_initpki

# === 步骤 4: 创建 docker-compose.yml ===
cat > docker-compose.yml <<EOF
services:
  openvpn:
    image: kylemanna/openvpn
    container_name: openvpn
    restart: always
    ports:
      - "${VPN_PORT}:${VPN_PORT}/${VPN_PROTO}"
    volumes:
      - ${OVPN_DATA}:/etc/openvpn
    cap_add:
      - NET_ADMIN
    sysctls:
      net.ipv4.ip_forward: 1
      net.ipv6.conf.default.forwarding: 1
      net.ipv6.conf.all.forwarding: 1
EOF

# === 步骤 5: 启动服务 ===
docker-compose up -d

# === 步骤 6: 开启 IP 转发（临时 + 永久） ===
echo "net.ipv4.ip_forward = 1" >> /etc/sysctl.conf
sysctl -w net.ipv4.ip_forward=1

# === 步骤 7: 设置宿主机 iptables SNAT 规则（只做一次） ===
iptables -t nat -C POSTROUTING -s ${VPN_SUBNET} -o ${NET_IFACE} -j MASQUERADE 2>/dev/null
if [ $? -ne 0 ]; then
  iptables -t nat -A POSTROUTING -s ${VPN_SUBNET} -o ${NET_IFACE} -j MASQUERADE
  echo "[+] 添加 NAT 规则成功: VPN ${VPN_SUBNET} 出接口 ${NET_IFACE}"
else
  echo "[✓] NAT 规则已存在，跳过添加"
fi

echo -e "\n🎉 OpenVPN 安装完成！请使用 ovpn_getclient 创建客户端配置文件。"
