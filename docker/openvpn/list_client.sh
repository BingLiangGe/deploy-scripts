#!/bin/bash

docker exec -it openvpn sh -c '\
for crt in /etc/openvpn/pki/issued/*.crt; do \
  cn=$(basename "$crt" .crt); \
  start=$(openssl x509 -in "$crt" -noout -startdate | cut -d= -f2); \
  echo "$cn  $start"; \
done'
