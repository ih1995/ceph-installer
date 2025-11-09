#! /bin/bash
# Programming and idea by : Iman Homayouni
# GitLab : http://gitlab.homayouni.info/
# Email : iman@homayouni.info
# Last update : Sun, 09 Nov 2025 16:07:00
# ceph-installer v2
# ------------------------------------------------------------------------------------------------------------------------------------- #

# Container registry repo address 
registry_repo='registry.homayouni.info'

# Debian repo for version 19 [squid]
deb_repo='http://mirror.homayouni.info/download.ceph.com/debian-squid/'
deb_repo_key='http://mirror.homayouni.info/download.ceph.com/release.asc'

# looking for registry_repo ip address
registry_ip=$(nslookup "$registry_repo" | grep Address | tail -n 1 | cut -d ' ' -f 2)

# change directory to temp
cd /tmp/

# download check-root-privilege project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/check-root-privilege -b main

# run check-root-privilege script
bash /tmp/check-root-privilege/check-root-privilege.sh &> /dev/null
[ "$?" != "0" ] && echo 'Permission denied. use root user' && exit 1

# download find-os-version project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/find-os-version -b main

# run find-os-version script
bash /tmp/find-os-version/find-os-version.sh | grep -i 'jammy' &> /dev/null
[ "$?" != "0" ] && echo 'Only jammy distribution [Linux Ubuntu 22.04] supported' && exit 1

# print msg on terminal
echo "[>] -------------------------------------------------------------------------------- [<]"
echo "[>] It's necessary to update all nodes clock together"
echo "[>] We want to install docker-ce [Instead of podman]"
echo -en "[>] Press enter to continue " ; read null
echo "[>] -------------------------------------------------------------------------------- [<]"

# wait time
sleep 3

# back to /opt
cd /opt/

# download docker-installer project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/docker-installer

# move to project
cd docker-installer

# install docker-ce
bash docker-installer.sh

# install ceph repo cert on system
wget -q -O- "$deb_repo_key" | apt-key add -

# add repo on system
echo "deb $deb_repo jammy main" > /etc/apt/sources.list.d/ceph.list

# update packages
apt-get update

# install main packages
apt-get install -y cephadm ceph-common lvm2 net-tools

# create daemon.json file for docker
touch /etc/docker/daemon.json

# add some config to daemon.json file
echo '{' > /etc/docker/daemon.json
echo "\"insecure-registries\" : [ \"$registry_repo\", \"quay.io\"]" >> /etc/docker/daemon.json
echo '}' >> /etc/docker/daemon.json

# restart docker service
systemctl restart docker

# add quay.io record to /etc/hosts
grep "$registry_ip quay.io" /etc/hosts &> /dev/null || echo "$registry_ip quay.io" >> /etc/hosts

# print msg on terminal
echo "[>] -------------------------------------------------------------------------------- [<]"
echo "[>] You can find ceph public key in /etc/ceph/ceph.pub"
echo "[>] It's necessary to add ceph.pub to workers in /root/.ssh/authorized_keys"
echo "[>] Ok. Now you can cephadm bootstrap in master node. For example :"
echo "[>] cephadm bootstrap --mon-ip 192.168.1.11 --cluster-network 192.168.1.0/24"
echo "[>] -------------------------------------------------------------------------------- [<]"
