# AEXVA iOS development

AEXVA is a GPL-3.0 derivative of Hiddify v6.2.2.b1 (commit 018fb088429240a704c4ed4964dda3c4f8bcbb74). Preserve the upstream copyright notices and license; distribute corresponding source when distributing binaries.

On a Mac with Xcode, Flutter 3.50.3, the Go toolchain specified in the pinned core go.mod (Go 1.27.5), Git and CocoaPods:

1. Clone the AEXVA branch with its pinned submodule (HTTPS).
2. Run `make aexva-ios-prepare`. It builds the checked-in core revision locally instead of using the mutable upstream draft binary. This requires disk space, Go and the Xcode command line tools. The target automatically applies the versioned Mieru patch to the pinned sing-box source before building; do not use the unpatched upstream binary for the v3 subscription.
3. Open `ios/Runner.xcworkspace`.
4. Select your Apple Development Team and automatic signing for Runner, HiddifyPacketTunnel and HiddifyWidget. Enable the required App Groups and Network Extensions capabilities for the unique identifiers under `shop.aexva.vpn`.
5. Select a connected iPhone and run. VPN connectivity must be tested on a physical device.

The `aexva://import/v1/<base64url>` link accepts only HTTPS endpoints at sub.aexva.shop, uses an AEXVA v3 format selector, and retains per-host HWID. Ordinary remote subscriptions keep the upstream fallback logic. V3 is enabled on iOS, while other platforms keep the v2 format until their core build is patched. V3 requires the corresponding panel change, native export opt-in and SINGBOX response rule; native-disabled customers are **not supported yet**. The header is not client authentication.

Before release: verify all protocols on-device, icon rendering and signing, publish AEXVA privacy and terms documents, configure support contact, and finish Android/desktop branding. Sentry and automatic upstream Telegram/crash dialogs are disabled in this preview. AEXVA v3 builds a small source patch on top of the pinned core to pass UDP MTU (1280–1500) and MULTIPLEXING_OFF to the Mieru client library. TCP idle is server-side; MTU has no effect on TCP. XHTTP uses the dedicated generator on the panel; ordinary clients remain unchanged. Existing upstream schemes retained for widget and import compatibility.
