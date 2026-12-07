# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# The board is Google's SDV Media on Cuttlefish (device/google/sdv/aosp_cf_x86_64_sdv_media):
# x86_64, the 6.6 kernel and its virtual-device modules, virtio-gpu, the partitions, AVB with the
# test keys. Set before the include: Google's files take the first value.

# the root init: init reads this file and its imports only
LOCAL_ANDROIDBOOT_INIT_RC := /system/etc/init/hw/init.sdv_media_everyware_cf.rc
# the SDV RPC servers bind to this interface's address: loopback keeps them on the device, as
# on the RB3. Google's targets use a VLAN on the Ethernet tap, which reaches every Cuttlefish
# instance on the host's bridge: EVERYWARE_SDV_MESH=true builds the device that way, for a
# second VM that calls this one's services (sdv_media_everyware_cf.mk has the rest).
ifeq ($(EVERYWARE_SDV_MESH),true)
SDV_RPC_INTERFACE := sdv_rpc
else
SDV_RPC_INTERFACE := lo
endif

include device/google/sdv/aosp_cf_x86_64_sdv_media/BoardConfig.mk

# The browser (experimental, EVERYWARE_EXPERIMENTAL_BROWSER) runs from a Debian root in /data,
# about 1.5 GB with Cog (everyware's scripts/browser-root.sh); the SDV core base gives /data
# 950 MiB.
ifeq ($(EVERYWARE_EXPERIMENTAL_BROWSER),true)
BOARD_USERDATAIMAGE_PARTITION_SIZE := 4294967296 # 4 GiB
endif

# Wi-Fi: virt_wifi, a station on top of the Wi-Fi tap, and what it needs
BOARD_VENDOR_RAMDISK_KERNEL_MODULES += \
    $(SYSTEM_DLKM_SRC)/rfkill.ko \
    $(KERNEL_MODULES_PATH)/cfg80211.ko \
    $(KERNEL_MODULES_PATH)/virt_wifi.ko

# The platform's Power HAL (everyware.mk): the label of the service and the rights of its domain.
# Its clients are named in the product's own policy (hal_client_domain in sepolicy/product).
BOARD_VENDOR_SEPOLICY_DIRS += vendor/sdv-everyware/everyware/power/sepolicy

BOARD_VENDOR_SEPOLICY_DIRS += device/cf-everyware/sdv_media_everyware_cf/sepolicy/vendor
