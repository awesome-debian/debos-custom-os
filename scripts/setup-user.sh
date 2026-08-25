#!/bin/sh
set -e

echo "I: create user ${USERNAME}"
adduser --gecos "${USERNAME}" --disabled-password "${USERNAME}"
adduser "${USERNAME}" sudo
mkdir -p "/home/${USERNAME}/.ssh"
