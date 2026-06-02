#!/usr/bin/env bash
#
# FUNCTION: Starts up the container
#

on_stop() {
  set -x
  # Run all shutdown scripts
  [ -d "${SHUTDOWN_SCRIPTS_DIR?}" ] && find "${SHUTDOWN_SCRIPTS_DIR?}" -type f -print0 | sort -z | xargs -I {} -0 /bin/bash -c '[ -x "{}" ] && "{}"'
  /usr/bin/supervisorctl stop all
  rm -rf "${LOCK_DIR?}"
}


########
# MAIN
########

set -x
LOCK_DIR=/tmp/.lockdir
mkdir "${LOCK_DIR?}" 2>/dev/null || { echo "You can't run this script manually" >&2; exit 1; }
DIR="$(cd "$(dirname "$0")" && pwd -P)"
. "${DIR?}/utils.sh"

"${DIR?}/configs_restore.sh"

# Run all startup scripts
[ -d "${STARTUP_SCRIPTS_DIR?}" ] && find "${STARTUP_SCRIPTS_DIR?}" -type f -print0 | sort -z | xargs -I {} -0 /bin/bash -c '[ -x "{}" ] && "{}"'

/usr/bin/supervisord -c ${SUPER_CONF?}

trap on_stop SIGTERM

while :; do tail -f /var/log/supervisor/supervisord.log; done &
wait
