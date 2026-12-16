#!/bin/bash
apk add luci-app-ddns ddns-scripts-noip

uci del ddns.myddns_ipv6
uci set ddns.global=ddns
uci set ddns.global.ddns_dateformat='%F %R'
uci set ddns.global.ddns_loglines='250'
uci set ddns.global.ddns_rundir='/var/run/ddns'
uci set ddns.global.ddns_logdir='/var/log/ddns'
uci set ddns.myddns_ipv4=service
uci set ddns.myddns_ipv4.service_name='no-ip.com'
uci set ddns.myddns_ipv4.lookup_host='gaote.mynetgear.com'
uci set ddns.myddns_ipv4.use_api_check='0'
uci set ddns.myddns_ipv4.enabled='1'
uci set ddns.myddns_ipv4.use_ipv6='0'
uci set ddns.myddns_ipv4.domain='gaote.mynetgear.com'
uci set ddns.myddns_ipv4.username='vuduyhoang'
uci set ddns.myddns_ipv4.password='220687'
uci set ddns.myddns_ipv4.use_https='1'
uci set ddns.myddns_ipv4.ip_source='network'
uci set ddns.myddns_ipv4.ip_network='wan'
uci set ddns.myddns_ipv4.interface='wan'
uci set ddns.myddns_ipv4.use_syslog='2'
uci set ddns.myddns_ipv4.dns_server='8.8.8.8'
uci commit ddns
/etc/init.d/ddns restart