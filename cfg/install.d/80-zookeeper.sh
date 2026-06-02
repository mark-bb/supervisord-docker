#!/bin/bash
#
set -x
. "${ENV_FILES_DIR?}/zookeeper.sh"

# Create user
u=$(getent passwd ${ZK_UID?} 2>/dev/null) && userdel -r ${u%%:*}
g=$(getent group  ${ZK_UID?} 2>/dev/null) && groupdel   ${g%%:*}
groupadd -g ${ZK_UID?} ${ZK_USER?}
useradd -m -d "${ZK_HOME?}" -s /bin/bash -u ${ZK_UID?} -g ${ZK_UID?} ${ZK_USER?}

# Install the software
ZK_DISTRIB_DIR="${DISTRIB_DIR?}/zookeeper"
tar -xzf "${ZK_DISTRIB_DIR?}"/apache-zookeeper-*-bin.tar.gz -C "${ZK_INSTHOME_BASE?}"
ln -sr "${ZK_INSTHOME_BASE?}"/apache-zookeeper-* ${ZK_INSTHOME?}

# Save user's home dir
echo "${ZK_HOME?}" | tee -a "${CONFIG_LIST_FILE?}"
