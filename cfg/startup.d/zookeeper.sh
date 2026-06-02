#!/usr/bin/env bash
#

set -x
. "${ENV_FILES_DIR?}/zookeeper.sh"

: ${ZK_TICKTIME="2000"}
: ${ZK_CLIENTPORT="2181"}
: ${ZK_SERVERS="server.1=$(hostname -f):2888:3888"}

cat <<EOF | while IFS='' read -r dir; do install -m 755 -o ${ZK_USER?} -g ${ZK_USER?} -d "${dir?}"; done
${ZK_DATADIR?}
${ZK_DATALOGDIR?}
${ZK_CERTDIR?}
${ZK_CONFDIR?}
${ZK_LOGDIR?}
EOF

# Config
cat <<EOF | install -m 644 -o ${ZK_USER?} -g ${ZK_USER?} /dev/stdin "${ZK_CFG?}"
tickTime=${ZK_TICKTIME?}
dataDir=${ZK_DATADIR?}
dataLogDir=${ZK_DATALOGDIR?}

clientPort=${ZK_CLIENTPORT?}
# The number of ticks that the initial synchronization phase can take
initLimit=10

# The number of ticks that can pass between sending a request and getting an acknowledgement
syncLimit=5

# It is the maximum value that client may request and the server will accept.
# It is Ok to have high maxSessionTimeout on server to allow clients to work with high session timeout if they want.
# But we request session timeout of 30 seconds by default (you can change it with session_timeout_ms in ClickHouse config).
maxSessionTimeout=60000000

reconfigEnabled=true
standaloneEnabled=false
maxClientCnxns=2000
autopurge.snapRetainCount=10
autopurge.purgeInterval=1

#authProvider.super = org.apache.zookeeper.server.auth.DigestAuthenticationProvider

# To avoid seeks ZooKeeper allocates space in the transaction log file in blocks of preAllocSize kilobytes.
# The default block size is 64M. One reason for changing the size of the blocks is to reduce the block size
# if snapshots are taken more often. (Also, see snapCount).
preAllocSize=65536

# ZooKeeper logs transactions to a transaction log. After snapCount transactions are written to a log file a
# snapshot is started and a new transaction log file is started. The default snapCount is 10,000.
snapCount=10000

4lw.commands.whitelist=*

## Metrics Providers
# https://prometheus.io Metrics Exporter
metricsProvider.className=org.apache.zookeeper.metrics.prometheus.PrometheusMetricsProvider
metricsProvider.httpPort=7001
metricsProvider.exportJvmInfo=true

#server.1=<address1>:<quorum port>:<leader election port>[:role];[[<client port address>:]<client port>][;[<secure client port address>:]<secure client port>]
$(printf "${ZK_SERVERS?}" | awk -v RS=' ' '{print $0}')
EOF

# myid
ZK_MYID="$(printf "${ZK_SERVERS?}" | awk -v RS=' ' -v MYHOST=$(hostname -f) -F'=' '{ split($2, h, ":"); if (h[1] == MYHOST) { split($1, s, "."); print s[2]; }; }')"
[ -z "${ZK_MYID?}" ] && { printf "Configuration error.\nFQDN of the current host $(hostname -f) is not found in the servers list passed: ${ZK_SERVERS?}\n" >&2; exit 1; }
echo "${ZK_MYID?}" | install -m 644 -o ${ZK_USER?} -g ${ZK_USER?} /dev/stdin "${ZK_DATADIR?}/myid"

# Env
cat <<EOF | install -m 644 -o ${ZK_USER?} -g ${ZK_USER?} /dev/stdin "${ZK_CONFDIR?}/zookeeper-env.sh"
ZOO_LOG_DIR="${ZK_LOGDIR?}"
ZOO_LOG4J_PROP="INFO,ROLLINGFILE"
ZOOPIDFILE="${ZK_DATADIR?}/zookeeper_server.pid"
EOF
