#!/usr/bin/bash
if [ "%EUID" -ne 0 ]
then
	echo -e "this script must run as root (use 'sudo')"
	exit 1
fi
red="\e[1;31m"
cyan="\e[1;36m"
green="\e[32m"
reset="\e[0m"
clear
echo -e "${red}
+-----------------------------------+
${reset}"
figlet -f big Pcheck
echo -e "${cyan} by:user0day ${reset} " 
echo -e "${red}
+-----------------------------------+
${reset}"
read -p "insert the ip or domain of target :" ip
read -p "insert the port/ports(e.g 1-100) of target :" port
output_ping=$(timeout 2 ping $ip)
if echo "$output_ping" | grep -q "ttl="
then
	echo -e "${green}$ip is up${reset} "
else
	echo -e "${red}$ip seems down or ip or domain is Invalid${reset}"
	exit 1
fi
if [[ $port =~ ^([0-9]+)-([0-9]+)$ ]]
then
	start_port=${BASH_REMATCH[1]}
	end_port=${BASH_REMATCH[2]}
	echo "scanning ports from $start_port to $end_port on $ip ..."
	for (( port=start_port; port<=end_port; port++ ))
	do
		output=$(timeout 1 hping3 -S -p $port -c 1 $ip 2>/dev/null)
		outputu=$(timeout 1 hping3 --udp -p $port -c 1 $ip 2>/dev/null)
		if echo "$output" | grep -q "ttl=" || echo "$outputu" | grep -q "ip="
		then 

			echo -e "✅ ${green}port $port is open${reset}"
		else
			echo -e "❌ ${red}port $port is closed or filterd${reset} "
		fi
	done
elif [[ $port =~ ^[0-9]+$ ]]
then
	echo "scanning port $port on $ip ..."
	outputu=$(timeout 1 hping3 --udp -p $port -c 1 $ip 2>/dev/null)
	output=$(timeout 1 hping3 -S -p $port -c 1 $ip 2>/dev/null)
	if echo "$output" | grep -q "ttl=" || echo "$outputu" | grep -q "ip="
	then 
		echo -e "✅ ${green}port $port is open${reset}"
	else
		echo -e "❌ ${red}port $port is closed or filterd${reset} "
	fi
else 
	echo "🚫 Invalid port or port rang fomat (e.g 1-100 or 80) "
	exit 1
fi
