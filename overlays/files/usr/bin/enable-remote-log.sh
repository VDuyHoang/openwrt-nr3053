#!/bin/bash
uci set system.@system[0].log_ip='logs2.papertrailapp.com'
uci set system.@system[0].log_port='32506'
uci commit system