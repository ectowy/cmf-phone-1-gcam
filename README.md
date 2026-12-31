# SunCam — CMF Phone 1 (Tetris / MT6878) Only

> **⚠️ ONLY for Nothing CMF Phone 1 (`Tetris` / MediaTek `MT6878`).**
> Do **not** install or integrate on other devices — vendor Camera2 keys (`com.TetrisMtkKeys`), sensor noise models (`IMX882` / `GC16B3C`), `1/4×` Slow-Mo overrides, and Real-Tone calibration are tuned exclusively for CMF Phone 1.

**SunCam** is a tuned, ready-to-integrate Google Camera package for the **Nothing CMF Phone 1 (`Tetris` / MediaTek `MT6878` / `IMX882` rear + `GC16B3C` front)**, designed for effortless drop-in custom ROM integration (**LineageOS, crDroid, Evolution X, PixelOS, etc.**) via Soong (`Android.bp`) and Make (`tetris-gcam.mk`).

> **Based on Hasli GCam (`LMC8.4_R18F1`) · Tuned & packaged by `@sid_imp`**

---

## Highlights (`v1.0`)
- **Branding & Official Logo**: Named **SunCam** with the clean official default Google Camera adaptive logo (`assets/icon/`). Settings header & credits display **`SunCam · Based on Hasli GCam · by @sid_imp`**.
- **Natural / Leica Viewfinder Toggle (Zero Restart)**: Crisp **`32 dp`** circular toggle pill at the bottom-left of the viewfinder (`custom:gca_box="zoomSlider"`), exactly matching and mirroring the Auto Night Sight button (`32 dp` visible circle inside a generous `48 dp` tap target). Switches **`Natural ↔ Leica`** instantaneously with sync `commit()`, haptic click, and toast — **zero restart**.
- **Zero-Restart Front / Rear Lens Switch**: Patched `CameraSwitchButton$$ExternalSyntheticLambda0.smali` and defaulted `pref_disable_front_lib_key=1` so switching front ↔ rear never triggers LMC's `System.exit(0)` restart hack.
- **Native Pixel 6 Portrait AI**: Keeps all 6 neural networks (`ffv6_holo040820_normals_net`, `ffv6_holo040820_relighting_net`, `face_light_256_256`, `face_model_468`, `facedetector-front`, `tflite_vakunov_multi-subject`), forces RAW-domain optical blur (rear + front), neural hair/edge matting, Spotlight Enhance v1/v2, Firefly Portrait Light, and embedded GDepth XMP via `hfw.smali`.
- **High-Detail Multi-Frame HDR+ & Real-Tone Colors**:
  - **ZSL `9 / 7`**, **HDR+ Enhanced `15 / 12`** (rear / front) on crash-free **Wiener merge (`0`)** (`SABRE` merge crashes `libgcastartup.so` on MT6878 `IMX882` RAW10).
  - Deeper dynamic range (`pref_hdrregion_key = 6` / `35.0`), Portrait exposure fixed `-3 → 0`.
  - Richer balanced Real-Tone skin & colors: `Pixel 6 (14)` model, `Pixel 4 AWB (4 / 5)`, `satCCT = 1.11` (`R=1.04, G=1.00, B=1.01`) rear and `1.07` (`R=1.03, G=1.00, B=1.00`) front.
  - Reliable focus: `Motion AF` tracking ON, `8 s` AF hold, `IMX882` focus range `10.0`.
- **Verified MT6878 Vendor Keys (`com.TetrisMtkKeys`)**:
  - True **`1080p60` & `4K60`** video (`hfpsMode=1`, `eismode=1`, `previeweis=1`, `perf=1`, `fps=[60,60]`).
  - Smooth **`120 Hz`** UI / tab-switch animations (`preferredRefreshRate = 120.0f`).
  - Crash-free **`1/4×` Slow-Mo (`1080p@120 fps`) only** (`1/8×` / `240 fps` removed because MT6878 `camerahalserver` aborts on it).
  - Clean official Pixel Camera dropdown and Settings (Developer Settings, dead AUX lens menus, and Hasli/Telegram branding removed).

---

## Effortless Custom ROM Integration (No LMC / Apktool / Java Needed!)

ROM builders **do not** need to download `LMC8.4_R18F1.apk` or run `apktool` during a ROM build. Just clone this repo and fetch the signed, verified `SunCam.apk` from GitHub Releases!

### 1. Add to your ROM tree (`local_manifest.xml` or `git clone`)
```xml
<!-- .repo/local_manifests/tetris-gcam.xml -->
<manifest>
  <project name="ectowy/cmf-phone-1-gcam" path="vendor/nothing/tetris-gcam" remote="github" revision="main" />
</manifest>
```
Or manually:
```bash
git clone https://github.com/ectowy/cmf-phone-1-gcam.git vendor/nothing/tetris-gcam
```

### 2. Fetch the ready-to-use `SunCam.apk`
```bash
# Option A — Privileged prebuilt app (replaces Aperture/Camera2 at /product/priv-app/SunCam/)
./vendor/nothing/tetris-gcam/tools/fetch_apk.sh --mode prebuilt

# Option B — Non-privileged system app (coexists with Aperture at /system/app/SunCamSystem/)
./vendor/nothing/tetris-gcam/tools/fetch_apk.sh --mode system
```
*(Works with both private repos via `gh` CLI and public release URLs via `curl`.)*

### 3. Inherit in your device tree (`device/nothing/Tetris/lineage_Tetris.mk`)
```makefile
TETRIS_GCAM_MODE := prebuilt          # or: system
TETRIS_GCAM_OVERRIDE_STOCK := true    # set false to keep LineageOS Aperture / stock ROM cam
$(call inherit-product-if-exists, vendor/nothing/tetris-gcam/tetris-gcam.mk)
```

### Removing Stock / Custom ROM Camera Apps
Setting **`TETRIS_GCAM_OVERRIDE_STOCK := true`** (works in **both** `prebuilt` and `system` modes) automatically removes common ROM cameras via Soong `overrides`:
- **LineageOS / crDroid / EvoX**: `Aperture`, `ApertureLensLauncher`, `Snap`
- **AOSP**: `Camera2`, `Camera`
- **PixelOS / Go / Privacy / FOSS ROMs**: `GCamGO`, `GCamGOPrebuilt`, `GoogleCameraGo`, `GrapheneCamera`, `OpenCamera`, `SimpleCamera`, `FossifyCamera`

To keep the ROM's built-in camera alongside SunCam, set **`TETRIS_GCAM_OVERRIDE_STOCK := false`**. To remove any other ROM-specific camera module (e.g., `NtCamera`), add its Soong module name to the `overrides` array in [`prebuilt/Android.bp`](prebuilt/Android.bp) or [`system-app/Android.bp`](system-app/Android.bp).

### Optional Flags
| Flag | Default | Purpose |
|---|---|---|
| `TETRIS_GCAM_MODE` | `prebuilt` | `prebuilt` (`/product/priv-app/SunCam/`) or `system` (`/system/app/SunCamSystem/`) |
| `TETRIS_GCAM_OVERRIDE_STOCK` | `true` (`prebuilt`) / `false` (`system`) | Removes LineageOS `Aperture`, `Camera2`, `Snap`, `GCamGO`, etc. |
| `TETRIS_GCAM_ENABLE_PROPS` | `true` | Sets `ro.camera.disableHeicUltraHDR?=true` and `ro.camera.disableJpegR?=true` (matches `CMF-Phone-1` `vendor.prop`) |

---

## What's Working / What's Not

### Working
- **Rear Photo (`12 MP` / `4000×3000`, `IMX882`)** — Fast HDR+ (`ZSL 9`, `HDR+ Enh 15`, Wiener merge `0`, `hdrregion=6`, Real-Tone `Pixel 6 (14)`, `Pixel 4` AWB, `satCCT 1.11`, JPEG Q99).
- **Front Selfie (`2320×1744`, `GC16B3C`)** — HDR+ (`ZSL 7`, `HDR+ Enh 12`, `Pixel 4` AWB, `satCCT 1.07`, warm balanced skin tone).
- **Portrait Mode (Rear & Front)** — All 6 Pixel 6 neural networks restored (`normals_net`, `relighting_net`, `face_light_256_256`, `face_model_468`, `facedetector-front`, `multi-subject`), RAW-domain optical blur, neural matting, Spotlight Enhance v1/v2, Firefly Portrait Light, and embedded GDepth XMP.
- **Natural / Leica Viewfinder Toggle** — `32 dp` circular toggle pill mirroring Auto Night Sight (bottom-left); switches `Natural ↔ Leica` instantly with sync `commit()`, haptic click, and toast (**zero restart**).
- **Zero-Restart Front ↔ Rear Lens Switch** — LMC's `System.exit(0)` restart hack removed.
- **Night Sight & Auto Night Sight** — Working with balanced shadow/highlight dynamic range.
- **Video (`1080p60` Default & `4K60`)** — Enabled via `TetrisMtkKeys` (`hfpsMode=1`, `eismode=1`, `previeweis=1`, `perf=1`, `fps=[60,60]`).
- **Slow-Motion `1/4×` (`1080p@120 fps`)** — Working and crash-free.
- **`120 Hz` UI & Tab Switching** — `preferredRefreshRate = 120.0f`, steady `30 fps` viewfinder (`pref_vfres_key=0`), tooltips/education popups silenced.
- **ROM Integration (`prebuilt` & `system`)** — Soong `Android.bp` + Make `tetris-gcam.mk`, `tools/fetch_apk.sh`, and optional `TETRIS_GCAM_OVERRIDE_STOCK` to remove `Aperture`, `Camera2`, `Snap`, `GCamGO`, etc.

### Not Working / Known Limitations
- **`50 MP` Native Remosaic (`8192×6144`)** — Not available in GCam; `camerahalserver` does not advertise `ULTRA_HIGH_RESOLUTION_SENSOR` or `RAW10`/`RAW_SENSOR` at `8192×6144` (only `JPEG`/`YUV`, gated to Nothing's privileged `NtCamera` stack).
- **`1/8×` Slow-Motion (`240 fps`)** — Unsupported on MT6878 `camerahalserver` (causes HAL abort/crash); intentionally removed from UI.
- **`SABRE` Merge (`merge=1` / `sabre=1`)** — Crashes `libgcastartup.so` on shutter tap on MT6878 `IMX882` `RAW10`; kept safely on Wiener merge (`0`).
- **2 MP Auxiliary Sensor (`SC202CS`)** — Intentionally hidden / unused.
- **Hexagon DSP / Halide** — Disabled (`pref_hexagon_key=0`); MediaTek `MT6878` is not Qualcomm Snapdragon.
- **HEIC UltraHDR / JPEG-R** — Disabled (`ro.camera.disableHeicUltraHDR=true`, `ro.camera.disableJpegR=true`) to match `CMF-Phone-1` `vendor.prop`.
- **Speech Enhancer (`avenh`)** — Stripped to keep APK lightweight.
- **Non-CMF Phone 1 Devices** — Untested and unsupported; intended **only** for Nothing CMF Phone 1 (`Tetris` / `MT6878`).

---

## Hardware Note: Why 50 MP Isn't Available in GCam
`dumpsys media.camera` confirms the `IMX882` sensor physically supports `8192×6144` (`50 MP`) Quad-Bayer, **but**:
- `android.request.availableCapabilities` does **not** advertise `ULTRA_HIGH_RESOLUTION_SENSOR` (`16`).
- `pixelArraySize` / `activeArraySize` are capped at **`4000×3000` (`12 MP`)**.
- `availableStreamConfigurationsMaximumResolution` exposes `8192×6144` **only** as `JPEG` (`33`) and `YUV_420_888` (`35`) — **no `RAW10` / `RAW_SENSOR` stream** — and `com.nothing.camera.remosaic.status` is gated inside the privileged Nothing HAL (`camerahalserver`).

Because Google Camera's HDR+ pipeline requires `RAW` frames at `activeArraySize`, no unprivileged GCam APK can capture native `50 MP` RAW without modifying the vendor HAL itself (as the privileged `NtCamera` stack does). **SunCam** focuses on fast, cross-ROM **`12 MP` HDR+ (`4000×3000`, `15`-frame stack)** with rich real detail and true-to-life Real-Tone colors.

---

## Optional: Maintainer Rebuild from Upstream
If you want to inspect or modify the reproducible patches yourself:
```bash
./tools/build_for_rom.sh --base /path/to/LMC8.4_R18F1.apk --mode prebuilt
```
*(Or use LineageOS's open-source Soong-native camera [`CMF-Phone-1/platform_packages_apps_Aperture`](https://github.com/CMF-Phone-1/platform_packages_apps_Aperture) if you prefer building strictly from source with zero GCam binaries.)*

---

## Credits & Acknowledgements
Full credit goes to the original authors and open-source contributors:

- **Google LLC** — Google Camera 8.4 base application, Real-Tone imaging pipeline, Portrait/Depth/3D-Normals/Relighting neural networks, and the official default Google Camera logo base.
- **Hasli** — `LMC 8.4 R18F1` modification base, UI controls, and Leica button framework (`MC.UI.Button.Leica`).
- **Arnova8G2, BSG, Savitar, CStark, K.Chen, Rakin, Archesolus** — GCam community mod frameworks, AWB profiles, and sensor noise models (`IMX766_2` / `IMX616`).
- **[CMF-Phone-1](https://github.com/CMF-Phone-1)** — `android_device_nothing_Tetris` device tree (`vendor.prop`, `LineageApertureResTarget`) and `platform_packages_apps_Aperture` MT6878 `hfpsMode=1` reference.
- **iBotPeaches** — [Apktool](https://github.com/iBotPeaches/Apktool).
- **patrickfav** — [uber-apk-signer](https://github.com/patrickfav/uber-apk-signer).
- **@sid_imp** — CMF Phone 1 (`Tetris` / `MT6878`) tuning, `TetrisMtkKeys` smali hook, Portrait `hfw.smali`/`hfx.smali` restoration, zero-restart `Natural / Leica` viewfinder toggle, zero-restart lens switch fix, Real-Tone skin/color calibration, and Soong/Make ROM integration.

---

## License / Distribution
Do not redistribute proprietary binaries you do not have rights to distribute. Keep private release assets private or rebuild from your own upstream `LMC8.4_R18F1.apk` using `tools/build_for_rom.sh`.
