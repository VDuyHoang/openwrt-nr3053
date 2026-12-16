#!/bin/bash
uci set network.@bridge-vlan[0]=bridge-vlan
uci set network.@bridge-vlan[0].device='br-lan'
uci set network.@bridge-vlan[0].vlan='21'
uci set network.@bridge-vlan[0].ports='lan1' 'lan2' 'lan3:t'
uci set network.@bridge-vlan[1]=bridge-vlan
uci set network.@bridge-vlan[1].device='br-lan'
uci set network.@bridge-vlan[1].vlan='22'
uci set network.@bridge-vlan[1].ports='lan3:t'
uci set network.@bridge-vlan[2]=bridge-vlan
uci set network.@bridge-vlan[2].device='br-lan'
uci set network.@bridge-vlan[2].vlan='30'
uci set network.@bridge-vlan[2].ports='lan3:t'

uci set network.lan=interface
uci set network.lan.device='br-lan.21'
uci set network.lan.proto='static'
uci set network.lan.multipath='off'
uci set network.lan.dns='192.168.21.9'
uci set network.lan.delegate='0'
uci set network.lan.ipaddr='192.168.21.111/24'

uci set network.wlan=interface
uci set network.wlan.proto='static'
uci set network.wlan.device='br-lan.22'
uci set network.wlan.multipath='off'
uci set network.wlan.ipaddr='192.168.22.99/24'

uci set network.guest=interface
uci set network.guest.proto='static'
uci set network.guest.device='br-lan.30'
uci set network.guest.ipaddr='192.168.30.99'
uci set network.guest.netmask='255.255.255.0'
uci set network.guest.multipath='off'
uci set network.guest.dns='192.168.21.9'
uci set network.guest.ip6assign='64'
uci set network.guest.ip6class='wan_6'

uci set network.@route[1]=route
uci set network.@route[1].target='100.96.0.0/12'
uci set network.@route[1].gateway='192.168.21.9'
uci set network.@route[2]=route
uci set network.@route[2].interface='lan'
uci set network.@route[2].target='172.28.192.1/32'
uci set network.@route[2].gateway='192.168.21.9'
uci set network.@route[3]=route
uci set network.@route[3].target='52.5.96.96/32'
uci set network.@route[3].gateway='192.168.21.9'
uci set network.@route[4]=route
uci set network.@route[4].target='54.157.137.27/32'
uci set network.@route[4].gateway='192.168.21.9'
uci commit network
service network restart

uci set dhcp.lan=dhcp
uci set dhcp.lan.interface='lan'
uci set dhcp.lan.start='100'
uci set dhcp.lan.limit='150'
uci set dhcp.lan.leasetime='12h'
uci set dhcp.lan.dhcpv4='disabled'
uci set dhcp.lan.ra_dns='1'
uci set dhcp.lan.ignore='1'

uci set dhcp.wlan=dhcp
uci set dhcp.wlan.interface='wlan'
uci set dhcp.wlan.start='100'
uci set dhcp.wlan.limit='150'
uci set dhcp.wlan.leasetime='12h'
uci set dhcp.wlan.dhcpv4='disabled'

uci set dhcp.guest=dhcp
uci set dhcp.guest.interface='guest'
uci set dhcp.guest.start='100'
uci set dhcp.guest.limit='150'
uci set dhcp.guest.leasetime='12h'
uci set dhcp.guest.dhcpv4='disabled'
uci set dhcp.guest.ra='server'
uci set dhcp.guest.ra_preference='medium'
uci set dhcp.guest.dns_service='0'

uci set dhcp.odhcpd=odhcpd
uci set dhcp.odhcpd.leasefile='/tmp/odhcpd.leases'
uci set dhcp.odhcpd.leasetrigger='/usr/sbin/odhcpd-update'
uci set dhcp.odhcpd.loglevel='4'
uci set dhcp.odhcpd.piodir='/tmp/odhcpd-piodir'
uci set dhcp.odhcpd.hostsdir='/tmp/hosts'


uci set dhcp.@relay[0]=relay
uci set dhcp.@relay[0].local_addr='192.168.22.99'
uci set dhcp.@relay[0].server_addr='192.168.21.9'
uci set dhcp.@relay[1]=relay
uci set dhcp.@relay[1].local_addr='192.168.30.99'
uci set dhcp.@relay[1].server_addr='192.168.21.9'
uci commit dhcp
service dnsmasq restart

