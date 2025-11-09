#! /bin/bash
# Programming and idea by : Iman Homayouni
# GitLab : http://gitlab.homayouni.info/
# Email : iman@homayouni.info
# Last update : Sun, 09 Nov 2025 16:07:00
# ceph-installer v2
# ------------------------------------------------------------------------------------------------------------------------------------- #

# static variable
repo='registry.homayouni.info'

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
echo "[>] --------------------------------------------------------------------------- [<]"
echo "[>] It's necessary to update all nodes clock together"
echo "[>] We want to install docker-ce [Instead of podman]"
echo "[>] Press enter to continue " ; read null
echo "[>] --------------------------------------------------------------------------- [<]"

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

# install main packages
apt-get install -y cephadm ceph-common lvm2 net-tools

# print msg on terminal
echo "[>] --------------------------------------------------------------------------- [<]"
echo "[>] Repo is : $repo"
echo "[>] We want to change repos in /usr/sbin/cephadm file"
echo "[>] Press enter to continue " ; read null
echo "[>] --------------------------------------------------------------------------- [<]"

# wait time
sleep 3

# change default repo to local repo
sed -i "s/quay.io/$repo/g" /usr/sbin/cephadm
sed -i "s/quay.io/$repo/g" /usr/sbin/cephadm

# print msg on terminal
echo "[>] --------------------------------------------------------------------------- [<]"
echo "[>] You can find ceph public key in /etc/ceph/ceph.pub"
echo "[>] It's necessary to add ceph.pub to workers in /root/.ssh/authorized_keys"
echo "[>] Ok. Now you can cephadm bootstrap in master node"
echo "[>] --------------------------------------------------------------------------- [<]"