# OpenWrt Performance Optimization

This guide covers wireless regulatory configuration, hardware acceleration, packet processing optimizations, and latency tuning for MediaTek-based OpenWrt devices.

Some features are mutually exclusive. Choose the appropriate configuration based on whether the device operates as a primary router or a standalone wireless access point.

## 1. Wireless Regulatory Configuration

Before enabling each wireless SSID, configure the correct regulatory country code.

This ensures that the wireless device follows the applicable frequency, channel, and transmit power regulations.

### Configure through LuCI

1. Navigate to **Network → Wireless**.
2. Click **Edit** on the wireless interface you want to configure.
3. Select the appropriate **Country Code**.
4. Click **Save** and **Apply**.

Alternatively, configure the regulatory domain temporarily through SSH:

```bash
iw reg set VN
```

Replace `VN` with the appropriate two-letter ISO country code.

> [!IMPORTANT]
> Always configure the country code according to the device's actual operating location. Runtime regulatory settings may not persist across reboots.

## 2. Hardware Acceleration

MediaTek SoCs support hardware acceleration to improve network throughput and reduce CPU utilization.

Hardware acceleration uses dedicated packet-processing hardware, commonly referred to as the Packet Processing Engine (PPE), to offload eligible network traffic from the CPU.

This can significantly improve routing performance, particularly on high-throughput connections.

However, hardware acceleration introduces trade-offs:

- Hardware Flow Offloading (HFO) is incompatible with SQM.
- Wireless Ethernet Dispatch (WED) can bypass AQL, potentially increasing Wi-Fi latency.
- Hardware acceleration behavior depends on the chipset, driver, and OpenWrt version.

Hardware acceleration is not necessarily enabled by default.

### 2.1. Hardware Flow Offloading (HFO)

Hardware Flow Offloading accelerates eligible routed and NAT traffic using dedicated hardware.

**Limitation:** HFO is incompatible with SQM because offloaded traffic bypasses the normal software traffic-processing path used by SQM.

#### Enable through LuCI

1. Navigate to **Network → Firewall**.
2. Locate **Flow Offloading**.
3. Select **Hardware flow offloading** as the offloading type.
4. Click **Save** and **Apply**.

Alternatively, configure flow offloading through `/etc/config/firewall`.

> [!WARNING]
> Do not enable hardware flow offloading when SQM is required for bufferbloat management.

### 2.2. Wireless Ethernet Dispatch (WED)

WED offloads eligible wireless traffic processing to dedicated hardware, reducing CPU overhead.

This feature is particularly useful on supported MediaTek platforms.

**Limitation:** WED can bypass AQL (Airtime Queue Limits), potentially increasing wireless latency under load.

WED is not currently exposed through LuCI in the configuration described by this guide.

To enable it, configure the appropriate driver module parameter.

Example for the `mt7915e` driver:

```bash
options mt7915e wed_enable=Y
```

Place the configuration in the appropriate module-options file supported by your OpenWrt release.

Reboot the device to apply the change.
OR
```bash
rmmod mt7915e
modprobe mt7915e wed_enable=Y
```
this will active module without reboot the device, but notice the wifi will be stop during this step
#### Verify WED status

```bash
cat /sys/module/mt7915e/parameters/wed_enable
```

Expected output:

- `Y`: WED enabled.
- `N`: WED disabled.

#### Verify PPE traffic offloading

Traffic offloaded to the PPE can be inspected through debugfs:

```bash
cat /sys/kernel/debug/ppe0/bind
cat /sys/kernel/debug/ppe1/bind
```

The available interfaces and output depend on the SoC and driver implementation.

## 3. Other Performance Optimizations

### 3.1. Packet Steering

Packet Steering distributes network packet processing across available CPU cores.

For dual-core devices, enabling Packet Steering across all available CPUs is generally recommended, especially when using SQM.

When hardware flow offloading is enabled, its impact on offloaded traffic is reduced because eligible flows are processed by dedicated hardware.

#### Configure through LuCI

1. Navigate to **Network → Interfaces**.
2. Open **Global Network Options**.
3. Enable **Packet Steering**.
4. Enable **RPS** and use the suggested configuration.
5. Click **Save** and **Apply**.

### 3.2. IRQ Balancing

IRQ balancing distributes hardware interrupt processing across CPU cores.

It can help distribute system workloads but does not directly increase network bandwidth.

#### Install and enable

```bash
opkg update
opkg install luci-app-irqbalance
```

Then:

1. Navigate to **Services → irqbalance**.
2. Enable the service.
3. Save and apply the configuration.

> [!NOTE]
> Package management commands and package availability may differ between OpenWrt releases.

### 3.3. Airtime Queue Limits (AQL)

The MediaTek `mt76` mac80211 wireless driver supports Airtime Queue Limits (AQL).

AQL helps control wireless transmission queues to reduce excessive queuing and improve latency under load.

The default values are generally sensible. However, reducing TX queue limits can further improve latency at the expense of peak throughput.

Values in the range of 1500–2500 have been reported to provide good latency results in some configurations. Actual results depend on wireless clients, interference, channel conditions, and traffic patterns.

> [!WARNING]
> AQL tuning is incompatible with WED when WED bypasses the AQL-controlled transmission path.

#### Check current AQL limits

```bash
cat /sys/kernel/debug/ieee80211/phy*/aql_txq_limit
```

#### Example: Adjust AQL limits

The following example applies lower and upper queue limits to both wireless PHYs:

```bash
for ac in 0 1 2 3; do
    echo "$ac 2500 8500" > /sys/kernel/debug/ieee80211/phy0/aql_txq_limit
done

for ac in 0 1 2 3; do
    echo "$ac 2500 8500" > /sys/kernel/debug/ieee80211/phy1/aql_txq_limit
done
```

Adjust the values according to your latency and throughput requirements.

#### Persist AQL settings across reboots

To retain the configuration, add the following commands to `/etc/rc.local` before its final `exit 0`:

```bash
# AQL tuning
aql_txq_limit_l=2500
aql_txq_limit_h=8500

for phy in phy0 phy1; do
    for ac in 0 1 2 3; do
        echo "$ac $aql_txq_limit_l $aql_txq_limit_h" \
            > "/sys/kernel/debug/ieee80211/$phy/aql_txq_limit"
    done
done
```

> [!NOTE]
> Ensure that the wireless interfaces and debugfs entries are available before executing these commands. If necessary, use a dedicated startup service that runs after wireless initialization.

## 4. Access Point Mode (Dumb AP)

When configuring the device as a standalone wireless access point (Dumb AP), follow the OpenWrt Bridged AP configuration guide.

A Dumb AP bridges wireless and wired clients to the existing LAN rather than performing routing or NAT.

Consequently, some hardware acceleration features provide little or no benefit.

### 4.1. Flow Offloading

A Dumb AP does not perform routing or NAT.

Therefore, Software Flow Offloading (SFO) and Hardware Flow Offloading (HFO) generally provide no benefit.

It is recommended to leave both disabled.

### 4.2. Wireless Ethernet Dispatch (WED)

A Dumb AP typically has more available CPU headroom because it does not perform routing, NAT, or other gateway-related processing.

For latency-sensitive wireless workloads, leaving WED disabled allows the normal AQL-controlled transmission path to remain available.

However, WED can still be enabled if wireless traffic offloading is desired.

If enabling WED on a bridged AP:

1. Enable WED using the driver configuration described earlier.
2. Install the `bridger` package.
3. Configure bridged traffic acceleration.
4. Optionally, edit `/etc/config/bridger` to exclude specific devices or bridges from accelerated forwarding.

The `bridger` package uses BPF-based processing to track and offload eligible bridged traffic.

> [!NOTE]
> Verify compatibility between the SoC, wireless driver, WED implementation, and bridger package before enabling bridged traffic acceleration.

## 5. Feature Compatibility

| Feature | Router | Dumb AP | Considerations |
|---|---|---|---|
| Software Flow Offloading | Optional | Unnecessary | May interfere with SQM |
| Hardware Flow Offloading | Optional | Unnecessary | Incompatible with SQM |
| WED | Optional | Optional | Can bypass AQL |
| Packet Steering | Recommended | Optional | Useful for CPU distribution |
| IRQ Balancing | Optional | Optional | Helps distribute interrupts |
| AQL | Recommended | Recommended | Not compatible with WED bypass |

## 6. General Recommendations

- **Maximum routing throughput:** Consider HFO and WED if supported and SQM/AQL are not required.
- **Low-latency routing:** Prefer SQM, Packet Steering, and AQL; avoid incompatible hardware offloading.
- **Low-latency wireless AP:** Prefer AQL with WED disabled.
- **Bridged AP acceleration:** Consider WED and bridger when supported and when additional offloading is necessary.

Always benchmark throughput, latency, and CPU utilization after changing these settings. The optimal configuration depends on the hardware, firmware, wireless environment, and workload.
## 7. References and Credits

This documentation is based on the official OpenWrt Wiki, OpenWrt device-specific documentation, and community-contributed configuration guides.

The following resources are recommended for additional information and technical details.

### Official OpenWrt Documentation

| Reference | Description |
|---|---|
| [Wi-Fi Configuration](https://openwrt.org/docs/guide-user/network/wifi/basic) | Wireless configuration, country codes, and regulatory settings. |
| [SQM (Smart Queue Management)](https://openwrt.org/docs/guide-user/network/traffic-shaping/sqm) | SQM configuration, hardware offloading compatibility, and packet steering recommendations. |
| [SQM Details](https://openwrt.org/docs/guide-user/network/traffic-shaping/sqm-details) | Advanced SQM configuration and queue management. |
| [Bridged AP](https://openwrt.org/docs/guide-user/network/wifi/bridgedap) | Wireless access point and bridge configuration. |
| [OpenWrt User Guide](https://openwrt.org/docs/guide-user/start) | General OpenWrt configuration and administration documentation. |

### Credits

- OpenWrt Project and contributors for the official documentation.
- OpenWrt community members for hardware-specific configuration examples, performance testing, and optimization recommendations.
- MediaTek and Linux wireless driver developers for hardware acceleration and wireless queue management support.

> [!NOTE]
> Some configuration examples in this guide are hardware- and driver-specific rather than universal OpenWrt recommendations. Always verify compatibility with your device, wireless driver, kernel version, and OpenWrt release before applying them.

Documentation links and configuration details may change as OpenWrt evolves.

**Project:** [OpenWrt](https://openwrt.org/)

**Documentation:** [OpenWrt Wiki](https://openwrt.org/docs/start)

**License:** Refer to the respective OpenWrt documentation and project licensing terms.