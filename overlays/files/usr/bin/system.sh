#!/bin/bash
uci del system.ntp.server
uci add_list system.ntp.server='2.openwrt.pool.ntp.org'
uci add_list system.ntp.server='192.168.21.9'
uci commit system