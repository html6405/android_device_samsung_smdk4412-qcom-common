// SPDX-License-Identifier: Apache-2.0
#ifndef EXYNOS4_MODEM_TRANSPORT_PROFILE_H
#define EXYNOS4_MODEM_TRANSPORT_PROFILE_H

/* Explicit product opt-in: no permissive transport fallback for other boards. */
#if defined(EXYNOS4_MODEM_PROFILE_SHARED_LTE)
#define MODEM_PRIMARY_PATH "/sys/class/net/rmnet_usb0/device"
#define MODEM_QMUX_SOCKET "/dev/socket/qmux_radio/qmux_connect_socket"
#define MODEM_USB_PREFIX_FORMAT "/sys/devices/platform/s5p-ehci/usb%u/"
#define MODEM_USB_PARENT_FORMAT "/sys/devices/platform/s5p-ehci/usb%u/%u-2"
#define MODEM_USB_IFACE_FORMAT "/sys/devices/platform/s5p-ehci/usb%u/%u-2/%u-2:1.6"
#define MODEM_USB_DRIVER "/sys/bus/usb/drivers/rmnet_usb"
#define MODEM_USB_VENDOR "05c6"
#define MODEM_USB_PRODUCT "904c"
#define MODEM_USB_INTERFACE "06"
#define MODEM_RILD_PATH "/vendor/bin/hw/rild"
// N8020/N5120/I9305 geometry is measured; verify t0lte on its first boot.
#define MODEM_LOG_TAG "exynos4-rild-gate"
#define MODEM_READY_PROPERTY "sys.exynos4.modem.transport_ready"
#define MODEM_GENERATION_PROPERTY "sys.exynos4.modem.transport_generation"
#else
#error "Select a reviewed Exynos4 modem transport profile"
#endif

#endif
