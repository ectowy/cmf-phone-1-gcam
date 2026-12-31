#
# SunCam — CMF Phone 1 (Tetris / MT6878) Only — Drop-In Custom ROM Integration
# Based on Hasli GCam (LMC8.4 R18F1) · Tuned & packaged by @sid_imp
#
# Reference device tree: https://github.com/CMF-Phone-1/android_device_nothing_Tetris
#
# Quick Setup (no LMC patching / no apktool / no Java needed during ROM builds):
#   1. Clone to vendor/nothing/tetris-gcam
#   2. Fetch the signed APK:
#        ./vendor/nothing/tetris-gcam/tools/fetch_apk.sh --mode prebuilt   # or: system
#   3. Add to device/nothing/Tetris/lineage_Tetris.mk:
#        TETRIS_GCAM_MODE := prebuilt           # or: system
#        TETRIS_GCAM_OVERRIDE_STOCK := true     # removes Aperture, Camera2, Snap, GCamGO, etc.
#        $(call inherit-product-if-exists, vendor/nothing/tetris-gcam/tetris-gcam.mk)
#
# Optional flags:
#   TETRIS_GCAM_OVERRIDE_STOCK := true|false   (default: true in prebuilt, false in system)
#     When true, overrides: Aperture, ApertureLensLauncher, Camera2, Camera, Snap,
#     GCamGO, GCamGOPrebuilt, GoogleCameraGo, GrapheneCamera, OpenCamera, SimpleCamera,
#     FossifyCamera.
#   TETRIS_GCAM_ENABLE_PROPS   := true|false   (default: true)
#

TETRIS_GCAM_PATH := vendor/nothing/tetris-gcam
TETRIS_GCAM_MODE ?= prebuilt

ifeq ($(TETRIS_GCAM_MODE),prebuilt)
    ifeq ($(wildcard $(TETRIS_GCAM_PATH)/prebuilt/SunCam.apk),)
        $(warning SunCam.apk not found in $(TETRIS_GCAM_PATH)/prebuilt/. Run: ./$(TETRIS_GCAM_PATH)/tools/fetch_apk.sh --mode prebuilt)
    endif
    TETRIS_GCAM_OVERRIDE_STOCK ?= true
    PRODUCT_SOONG_NAMESPACES += $(TETRIS_GCAM_PATH)/prebuilt
    ifeq ($(TETRIS_GCAM_OVERRIDE_STOCK),true)
        PRODUCT_PACKAGES += SunCam
    else
        PRODUCT_PACKAGES += SunCamCoexist
    endif
    # Privileged permissions ONLY apply to /product/priv-app/ builds
    PRODUCT_COPY_FILES += \
        $(TETRIS_GCAM_PATH)/configs/privapp-permissions-tetris-gcam.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-tetris-gcam.xml
else ifeq ($(TETRIS_GCAM_MODE),system)
    ifeq ($(wildcard $(TETRIS_GCAM_PATH)/system-app/SunCam.apk),)
        $(warning SunCam.apk not found in $(TETRIS_GCAM_PATH)/system-app/. Run: ./$(TETRIS_GCAM_PATH)/tools/fetch_apk.sh --mode system)
    endif
    TETRIS_GCAM_OVERRIDE_STOCK ?= false
    PRODUCT_SOONG_NAMESPACES += $(TETRIS_GCAM_PATH)/system-app
    ifeq ($(TETRIS_GCAM_OVERRIDE_STOCK),true)
        PRODUCT_PACKAGES += SunCamSystemOverride
    else
        PRODUCT_PACKAGES += SunCamSystem
    endif
else
    $(error Invalid TETRIS_GCAM_MODE='$(TETRIS_GCAM_MODE)'. Use 'prebuilt' or 'system'.)
endif

TETRIS_GCAM_ENABLE_PROPS ?= true
ifeq ($(TETRIS_GCAM_ENABLE_PROPS),true)
    # Verified CMF Phone 1 (Tetris / MT6878) properties matching vendor.prop
    PRODUCT_PRODUCT_PROPERTIES += \
        ro.camera.disableHeicUltraHDR?=true \
        ro.camera.disableJpegR?=true
endif

# Shared sysconfig (exempts background HDR+ processing from aggressive Doze)
PRODUCT_COPY_FILES += \
    $(TETRIS_GCAM_PATH)/configs/tetris-gcam-sysconfig.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/tetris-gcam-sysconfig.xml
