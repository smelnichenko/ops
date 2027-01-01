#!/bin/sh
# Run as root INSIDE the test VM: Docker with its compose plugin, from Docker's apt repository, for the test's
# Forgejo and Paca (compose.yml).
set -eu
export DEBIAN_FRONTEND=noninteractive
# the box as it comes has no package lists
apt-get update -qq
apt-get install -y -qq ca-certificates curl openssl
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian trixie stable" \
  >/etc/apt/sources.list.d/docker.list
apt-get update -qq
apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-compose-plugin
