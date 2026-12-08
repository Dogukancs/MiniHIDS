#!/bin/bash
set -e
mkdir -p /run/sshd
ssh-keygen -A
touch /var/log/auth.log
rsyslogd
nginx
/usr/sbin/sshd
exec dotnet MiniHIDS.dll