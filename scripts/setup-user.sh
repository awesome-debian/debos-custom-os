#!/bin/sh
set -e

USERNAME="$1"

echo "I: create user ${USERNAME}"
adduser --gecos "${USERNAME}" --disabled-password "${USERNAME}"
adduser "${USERNAME}" sudo
mkdir -p "/home/${USERNAME}/.ssh"
