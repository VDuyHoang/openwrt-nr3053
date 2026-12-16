#!/bin/bash
uci set firewall.@defaults[0].flow_offloading='1'
uci set firewall.@defaults[0].flow_offloading_hw='1'
#zone
uci add firewall zone
uci set firewall.@zone[-1].name='wlan'
uci set firewall.@zone[-1].input='REJECT'
uci set firewall.@zone[-1].output='ACCEPT'
uci set firewall.@zone[-1].forward='REJECT'
uci add_list firewall.@zone[-1].network='wlan'
uci add firewall forwarding
uci set firewall.@forwarding[-1].src='wlan'
uci set firewall.@forwarding[-1].dest='wan'
uci commit firewall

uci add firewall zone
uci set firewall.@zone[-1].name='guest'
uci set firewall.@zone[-1].input='REJECT'
uci set firewall.@zone[-1].output='ACCEPT'
uci set firewall.@zone[-1].forward='REJECT'
uci add_list firewall.@zone[-1].network='guest'
uci add firewall forwarding
uci set firewall.@forwarding[-1].src='guest'
uci set firewall.@forwarding[-1].dest='wan'
uci commit firewall

#forward wireguard-server
uci set firewall.@redirect[0]=redirect
uci set firewall.@redirect[0].dest='lan'
uci set firewall.@redirect[0].target='DNAT'
uci set firewall.@redirect[0].name='wireguard server'
uci set firewall.@redirect[0].family='ipv4'
uci set firewall.@redirect[0].src='wan'
uci set firewall.@redirect[0].src_dport='31194'
uci set firewall.@redirect[0].dest_ip='192.168.21.9'
uci set firewall.@redirect[0].dest_port='31194'

#Allow Guest|Wlan -> DHCP
uci add firewall rule
uci set firewall.@rule[-1].src='wlan'
uci set firewall.@rule[-1].name='Allow wlan -> DHCP'
uci add_list firewall.@rule[-1].proto='udp'
uci set firewall.@rule[-1].src_port='68'
uci set firewall.@rule[-1].dest_port='67'
uci set firewall.@rule[-1].target='ACCEPT'
uci commit firewall

uci add firewall rule 
uci set firewall.@rule[-1].src='guest'
uci set firewall.@rule[-1].name='Allow guest -> DHCP'
uci add_list firewall.@rule[-1].proto='udp'
uci set firewall.@rule[-1].src_port='68'
uci set firewall.@rule[-1].dest_port='67'
uci set firewall.@rule[-1].target='ACCEPT'
uci commit firewall

#Allow ->vmservice [DHCP NTP]
uci add firewall rule
uci set firewall.@rule[-1].src='*'
uci set firewall.@rule[-1].dest='lan'
uci set firewall.@rule[-1].name='Allow -> vmservice [DHCP NTP]'
uci set firewall.@rule[-1].dest_ip='192.168.21.9'
uci set firewall.@rule[-1].dest_port='67 123'
uci set firewall.@rule[-1].target='ACCEPT'
uci set firewall.@rule[-1].proto='udp'
uci set firewall.@rule[-1].family='ipv4'
uci commit firewall

#Allow [guest|wlan] -> iperf3
uci add firewall rule
uci set firewall.@rule[-1].src='guest'
uci set firewall.@rule[-1].name='Allow guest -> router [iperf3]'
uci set firewall.@rule[-1].dest_port='5201'
uci set firewall.@rule[-1].target='ACCEPT'
uci commit firewall

uci add firewall rule
uci set firewall.@rule[-1].src='wlan'
uci set firewall.@rule[-1].name='Allow wlan -> router [iperf3]'
uci set firewall.@rule[-1].dest_port='5201'
uci set firewall.@rule[-1].target='ACCEPT'
uci commit firewall

# ipv6 for Guest
uci add firewall rule
uci set firewall.@rule[-1].src='guest'
uci set firewall.@rule[-1].name='Guest-To-Router-ICMPv6'
uci set firewall.@rule[-1].target='ACCEPT'
uci set firewall.@rule[-1].enabled='1'
uci set firewall.@rule[-1].family='ipv6'
uci set firewall.@rule[-1].proto='icmp'
uci set firewall.@rule[-1].icmp_type='destination-unreachable' 'echo-request' 'neighbour-advertisement' 'neighbour-solicitation' 'packet-too-big' 'parameter-problem' 'router-solicitation' 'time-exceeded'
uci commit firewall

uci add firewall rule
uci set firewall.@rule[-1].src='guest'
uci set firewall.@rule[-1].dest='wan'
uci set firewall.@rule[-1].name='Guest-To-WAN-ICMPv6'
uci set firewall.@rule[-1].family='ipv6'
uci set firewall.@rule[-1].proto='icmp'
uci set firewall.@rule[-1].target='ACCEPT'
uci set firewall.@rule[-1].icmp_type='destination-unreachable' 'echo-request' 'packet-too-big' 'parameter-problem' 'time-exceeded'
uci commit firewall

# Allow Guest access Jellyfin Stremio
uci add firewall rule
uci set firewall.@rule[-1].src='guest'
uci set firewall.@rule[-1].dest='lan'
uci set firewall.@rule[-1].name='Allow-Guest-Jellyfin-Stremio'
uci set firewall.@rule[-1].proto='tcp'
uci set firewall.@rule[-1].dest_ip='192.168.21.9'
uci set firewall.@rule[-1].dest_port='80 443'
uci set firewall.@rule[-1].target='ACCEPT'
uci set firewall.@rule[-1].family='ipv4'
uci set firewall.@rule[-1].src_ip='192.168.30.18'
uci commit firewall

# Allow Guest access Cloudflare-Tunnel
uci add firewall rule
uci set firewall.@rule[-1].src='guest'
uci set firewall.@rule[-1].dest='lan'
uci set firewall.@rule[-1].proto='tcp'
uci set firewall.@rule[-1].dest_ip='100.96.0.64'
uci set firewall.@rule[-1].dest_port='80 8096'
uci set firewall.@rule[-1].target='ACCEPT'
uci set firewall.@rule[-1].family='ipv4'
uci set firewall.@rule[-1].src_ip='192.168.30.18'
uci set firewall.@rule[-1].name='Allow-Guest->Cloudflare-Tunnel'
uci commit firewall

# Allow Allow-WG-Routed-Host: gues/lan/wlan access site blocked by ISP
uci add firewall rule
uci set firewall.@rule[-1].src='*'
uci set firewall.@rule[-1].dest='lan'
uci set firewall.@rule[-1].name='Allow-WG-Routed-Host'
uci set firewall.@rule[-1].family='ipv4'
uci set firewall.@rule[-1].dest_port='80 443'
uci set firewall.@rule[-1].target='ACCEPT'
uci set firewall.@rule[-1].enabled='1'
uci set firewall.@rule[-1].icmp_type='echo-reply' 'echo-request'
uci set firewall.@rule[-1].dest_ip='52.5.96.96' '54.157.137.27'
uci set firewall.@rule[-1].proto='tcp' 'udp' 'icmp'
uci commit firewall

# Allow WLAN -> vmservice [http|https|dns|dhcp|ntp]
uci add firewall rule
uci set firewall.@rule[-1].src='wlan'
uci set firewall.@rule[-1].dest='lan'
uci set firewall.@rule[-1].name='WLAN->vmservice'
uci set firewall.@rule[-1].dest_ip='192.168.21.9'
uci set firewall.@rule[-1].dest_port='53 67 68 123 80 443'
uci set firewall.@rule[-1].target='ACCEPT'
uci set firewall.@rule[-1].enabled='1'
uci set firewall.@rule[-1].proto='tcp' 'udp' 'icmp'
uci commit firewall

# Allow Wlan -> CF Tunnel
uci add firewall rule
uci set firewall.@rule[-1].src='wlan'
uci set firewall.@rule[-1].dest='lan'
uci set firewall.@rule[-1].name='WLAN->CF Tunnel'
uci set firewall.@rule[-1].proto='tcp'
uci set firewall.@rule[-1].dest_ip='100.96.0.0/12'
uci set firewall.@rule[-1].dest_port='80 8096'
uci set firewall.@rule[-1].target='ACCEPT'
uci commit firewall

# Wlan Admin Manager
uci add firewall rule
uci set firewall.@rule[-1].src='wlan'
uci set firewall.@rule[-1].dest='lan'
uci set firewall.@rule[-1].name='WLAN Admin ->LAN'
uci set firewall.@rule[-1].src_ip='192.168.22.2'
uci set firewall.@rule[-1].target='ACCEPT'
uci commit firewall

# Allow WLAN [Admin] -> Router
uci add firewall rule
uci set firewall.@rule[-1].src='wlan'
uci set firewall.@rule[-1].name='WLAN Admin ->Router'
uci set firewall.@rule[-1].proto='tcp'
uci set firewall.@rule[-1].target='ACCEPT'
uci set firewall.@rule[-1].dest_port='22 80 443'
uci set firewall.@rule[-1].src_ip='192.168.22.2' '192.168.22.3'
uci commit firewall