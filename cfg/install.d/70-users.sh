#!/bin/bash
#
set -x
. "${ENV_FILES_DIR?}/users.sh"

# Create user
u=$(getent passwd ${CONT_OWNER_UID?} 2>/dev/null) && userdel -r ${u%%:*}
g=$(getent group  ${CONT_OWNER_GID?} 2>/dev/null) && groupdel   ${g%%:*}
groupadd -g ${CONT_OWNER_GID?} ${CONT_OWNER_GROUP?}
useradd -m -s /bin/bash -u ${CONT_OWNER_UID?} -g  ${CONT_OWNER_GROUP?} ${CONT_OWNER?}

cat <<EOF | tee /etc/sudoers.d/${CONT_OWNER?}
# Defaults env_keep += "VAR1 VAR2"
${CONT_OWNER?} ALL=(ALL) NOPASSWD: /usr/bin/supervisorctl *
${CONT_OWNER?} ALL=(ALL) NOPASSWD:SETENV: /setup/startup.sh
EOF

# Save user's home dir
echo "$(getent passwd ${CONT_OWNER?} | cut -d: -f6)" | tee -a "${CONFIG_LIST_FILE?}"
