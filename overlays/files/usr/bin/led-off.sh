#!/bin/bash
uci set system.@led[0]=led
uci set system.@led[0].name='Off'
uci set system.@led[0].sysfs='green:wan'
uci set system.@led[0].trigger='none'
uci set system.@led[0].default='0'
uci commit system