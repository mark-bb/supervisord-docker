#!/bin/bash
#
[ "${PKGMGR3?}" = "apt" -a ! -d "/run/sshd" ] && mkdir /run/sshd
/usr/bin/ssh-keygen -A
