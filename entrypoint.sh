#!/bin/bash
service rsyslog start
service ssh start
service nginx start
exec dotnet MiniHIDS.dll