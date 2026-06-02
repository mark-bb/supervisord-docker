#!/usr/bin/env bash
#

on_stop() {
  set -x
  "${ZK_INSTHOME?}/bin/zkServer.sh" --config "${ZK_CONFDIR?}" stop
}

set -x
DIR="$(cd "$(dirname "$0")" && pwd -P)"
. "${DIR?}/../utils.sh"
. "${ENV_FILES_DIR?}/zookeeper.sh"

# Start ZK
"${ZK_INSTHOME?}/bin/zkServer.sh" --config "${ZK_CONFDIR?}" start

trap on_stop SIGTERM

while :; do tail -f $(ls -1 -tr "${ZK_LOGDIR?}"/*.out | tail -1); done &
wait
