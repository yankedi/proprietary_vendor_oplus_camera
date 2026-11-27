#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := vendor/oplus/camera

# Blob dependencies
PRODUCT_PACKAGES += \
    OplusComponentPermissions \
    android.hardware.graphics.common-V3-ndk.vendor \
    vendor.oplus.hardware.cameraextension-V1-ndk \
    vendor.oplus.hardware.sendextcamcmd-V2-ndk \
    vendor.oplus.hardware.urcc-V1-ndk

# Permissions, init & sysconfig
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/init/init.oplus.camera.rc:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/init/init.oplus.camera.rc \
    $(LOCAL_PATH)/configs/permissions/oplus_camera_default_grant_permissions_list.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/default-permissions/oplus_camera_default_grant_permissions_list.xml \
    $(LOCAL_PATH)/configs/permissions/oplus_google_lens_config.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/oplus_google_lens_config.xml \
    $(LOCAL_PATH)/configs/permissions/privapp-permissions-oplus.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-oplus.xml \
    $(LOCAL_PATH)/configs/sysconfig/hiddenapi-package-oplus-whitelist.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/sysconfig/hiddenapi-package-oplus-whitelist.xml

# Properties
# Coexistence rules:
#  - persist.vendor.camera.privapp.list uses exact comma-separated matching (NEVER '*')
#  - vendor.camera.aux.packagelist is intentionally UNSET to preserve sm8750-common's
#    vendor.camera.aux.packageexcludelist so Aperture & 3rd-party apps keep aux cameras
#  - vendor.camera.skip_unconfigure.packagelist is strictly scoped to com.oplus.camera
#  - PKX110 CN01 OppoGallery2 package name is com.coloros.gallery3d
PRODUCT_PRODUCT_PROPERTIES += \
    persist.vendor.camera.privapp.list=com.oplus.camera,org.lineageos.aperture \
    vendor.camera.skip_unconfigure.packagelist=com.oplus.camera \
    ro.com.google.lens.oem_camera_package=com.oplus.camera \
    ro.com.google.lens.oem_image_package=com.coloros.gallery3d \
    ro.oplus.camera.defercap.support=1 \
    ro.oplus.system.camera.name=com.oplus.camera \
    ro.oplus.camera.defercap.all.quick.visible.support=1 \
    ro.oplus.camera.livephoto.support=1 \
    ro.camera.disableHeicUltraHDR=1 \
    oplus.software.camera.10bit=1 \
    ro.oplus.camera.facing.front.need.disable.nfc=1 \
    ro.oplus.camera.portrait.center.switch=oplus.switch.portrait.center \
    ro.oplus.camera.portrait_center.prefix=oplus.portrait.center. \
    ro.oplus.camera.video.beauty.switch=oplus.switch.video.beauty \
    ro.oplus.camera.video_beauty.prefix=oplus.video.beauty. \
    ro.oplus.camera.speechassist=true \
    ro.oplus.system.camera.flashlight=com.oplus.motor.flashlight \
    ro.camera.privileged.3rdpartyApp=com.mediatek.expert.mtkcamhelper;com.aiunit.aon; \
    persist.logd.log.load.camerahalserver.lower_limit=1000 \
    persist.logd.log.load.camerahalserver.threshold=800000 \
    persist.logd.log.load.camerahalserver.upper_limit=3000 \
    persist.logd.log.load.com.oplus.camera.lower_limit=1000 \
    persist.logd.log.load.com.oplus.camera.threshold=800000 \
    persist.logd.log.load.com.oplus.camera.upper_limit=3000 \
    persist.logd.log.load.vendor.qti.camera.provider-service_64.lower_limit=500 \
    persist.logd.log.load.vendor.qti.camera.provider-service_64.threshold=400000 \
    persist.logd.log.load.vendor.qti.camera.provider-service_64.upper_limit=1500

# Soong configuration flags (Android 17 / LineageOS 24.0 typed contract)
$(call soong_config_set_bool,camera,target_ships_oplus_cam,true)
$(call soong_config_set_bool,camera,allow_nonincreasing_timestamps,true)
$(call soong_config_set,camera,package_name,com.oplus.packageName)
$(call soong_config_set_bool,libbinder,binder_vm_size_4mb,true)

# SEPolicy
include vendor/oplus/camera/sepolicy/SEPolicy.mk

# Inherit extracted blobs
$(call inherit-product, vendor/oplus/camera/camera/camera-vendor.mk)
