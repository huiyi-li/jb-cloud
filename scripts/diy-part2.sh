#!/bin/bash
set -e

echo "=== [diy-part2] Patching SUPPORTED_DEVICES for KWrt web sysupgrade compatibility ==="
IPQ60XX_MK="target/linux/qualcommax/image/ipq60xx.mk"
if grep -q "define Device/jdcloud_re-ss-01" "$IPQ60XX_MK"; then
  if ! grep -A 12 "define Device/jdcloud_re-ss-01" "$IPQ60XX_MK" | grep -q "jdcloud,ax1800-pro"; then
    sed -i '/define Device\/jdcloud_re-ss-01/,/endef/ {
      /DEVICE_PACKAGES := ipq-wifi-jdcloud_re-ss-01/a\	SUPPORTED_DEVICES += jdcloud,ax1800-pro
    }' "$IPQ60XX_MK"
  fi
fi

echo "=== [diy-part2] Verifying jdcloud_re-ss-01 device block ==="
sed -n '/define Device\/jdcloud_re-ss-01/,/endef/p' "$IPQ60XX_MK"

echo "=== [diy-part2] Unlocking 1.608GHz & 1.8GHz CPU OPP in ipq6000-re-ss-01.dts ==="
RE_SS_01_DTS="target/linux/qualcommax/files/arch/arm64/boot/dts/qcom/ipq6000-re-ss-01.dts"
if [ -f "$RE_SS_01_DTS" ]; then
  sed -i 's/opp-supported-hw = <0x1>;/opp-supported-hw = <0xf>;/g' "$RE_SS_01_DTS"
  grep -A 2 -E "opp-1608000000|opp-1800000000" "$RE_SS_01_DTS" || true
fi

echo "=== [diy-part2] Setting default timezone & hostname ==="
sed -i "s/hostname='OpenWrt'/hostname='JB-AX1800'/g" package/base-files/files/bin/config_generate
sed -i "s/timezone='UTC'/timezone='CST-8'/g" package/base-files/files/bin/config_generate
if ! grep -q "zonename='Asia/Shanghai'" package/base-files/files/bin/config_generate; then
  sed -i "/timezone='CST-8'/a\\\t\tset system.@system[-1].zonename='Asia/Shanghai'" package/base-files/files/bin/config_generate
fi

echo "=== [diy-part2] Fixing luci-app-wol strict-mode undeclared variable bug ==="
LUCI_WOL="feeds/luci/applications/luci-app-wol/root/usr/share/rpcd/ucode/luci.wol"
if [ -f "$LUCI_WOL" ]; then
  sed -i 's/^\([[:space:]]*\)parts = map(/\1const parts = map(/' "$LUCI_WOL"
  grep -n "parts = map(" "$LUCI_WOL" || true
fi
