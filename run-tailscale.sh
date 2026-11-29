#!/usr/bin/env bash

/render/tailscaled --tun=userspace-networking --socks5-server=localhost:1055 &
PID=$!

until /render/tailscale up --authkey="${TAILSCALE_AUTHKEY}" --hostname="${RENDER_SERVICE_NAME}"; do
  sleep 0.1
done

tailscale_ip=$(/render/tailscale ip)
echo "Tailscale is up at IP ${tailscale_ip}"

socat TCP4-LISTEN:80,fork,reuseaddr SOCKS5:127.0.0.1:1055:100.66.66.66:8000 &
SOCAT_PID=$!

wait ${PID} ${SOCAT_PID}
