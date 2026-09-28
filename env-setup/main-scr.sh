#!/bin/bash

# remembering an orig user for sudo commands
declare -r ORIG_USER="$( whoami )"

echo $ORIG_USER
echo "checking the network" 
ping -c 2 -w 3 -q 8.8.8.8 >/dev/null
declare -i ping_rc=$?
if [ $ping_rc -eq 0 ]; then
    echo "network accessible" 
else
    echo "FATAL: network is unreachable, further setup is impossible" 1>&2
    exit 1
fi

echo -e "\n Please provide password for pcackage update:" 
# update packages, as a first basic step
sudo apt update && sudo apt upgrade -y

echo "ansible lookup" 
apt-cache show ansible $>/dev/null
declare -i ansible_rc=$?

if [ $ansible_rc -eq 0 ]; then
    echo "ansible has been successfully found, proceeding with install" 
    sudo apt install ansible -y 
else
    echo "FATAL: ansible not found" 1>&2
    exit 1 
fi

playbooks=($( ls "./ansiblestuff/playbooks/"*.yml ))
echo $playbooks

declare -a successful_validation
declare -a failed_validation

for playbook in ${playbooks[@]}; do
    ansible-playbook --syntax-check "$playbook" &>/dev/null
    if (( $? == 0 )); then
        successful_validation+=("$playbook")
    else
        failed_validation+=("$playbook")
    fi
done

# start playbooks which passed validation: 
ansible-playbook ${successful_validation[@]} --ask-become-pass