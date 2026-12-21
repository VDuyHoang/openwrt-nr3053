# Build Instructions

## 1. Clone the Project Repository

```bash
git clone https://github.com/VDuyHoang/openwrt-nr3053
cd openwrt-nr3053
```

## 2. Clone OpenWrt Source Code

```bash
git clone https://github.com/openwrt/openwrt
cd openwrt
```

## 3. Checkout OpenWrt 25.12

```bash
git checkout openwrt-25.12
```

## 4. Update and Install Feeds

```bash
./scripts/feeds update -a
./scripts/feeds install -a
```

## 5. Apply Project Configuration

```bash
../config.sh
```

## 6. Generate Default Configuration

```bash
make defconfig
```

## 7. Build Firmware

```bash
make V=s -j$(nproc)
```

**Build options:**
- `V=s`: Enable verbose build output.
- `-j$(nproc)`: Use all available CPU cores for parallel compilation.

## 8. Firmware Output

After a successful build, firmware images will be available in:

```text
bin/targets/
```