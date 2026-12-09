# iOS Metal host

This ARM64 diagnostic app opens an RSX Metal surface in UIKit and presents a
frame without a PS3 title. It installs separately from any other app.

On macOS with Xcode and the iOS SDK, prepare the pinned runtime with
`bash tools/setup.sh` from the repository root. Build with:

```sh
cmake -S ios -B build-ios -G Xcode \
  -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphoneos \
  -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=17.0 \
  -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO
cmake --build build-ios --config Release --target if2_metal_host --parallel 4
```

The iOS ARM64 Metal host workflow packages the unsigned diagnostic IPA.
A successful build verifies device architecture and SDK linkage. Launch the
signed diagnostic on a device to verify Metal initialization.

The game target still needs portable replacements or lifted fallbacks for its
Windows and x86-64 code paths, an iOS build of the guest shader translators,
and PPU/SPU input generated locally from the player's PS3 files.
