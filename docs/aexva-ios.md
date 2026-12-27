# AEXVA iOS development

AEXVA is a GPL-3.0 derivative of Hiddify v6.2.2.b1 (commit 018fb088429240a704c4ed4964dda3c4f8bcbb74). Preserve the upstream copyright notices and license; distribute corresponding source when distributing binaries.

On a Mac with Xcode, Flutter 3.50.3 and CocoaPods:

1. Clone the AEXVA branch with its pinned submodule (HTTPS).
2. Run `git submodule update --init --recursive` and `make ios-prepare`.
3. Run `cd ios && pod install && cd ..`; open `ios/Runner.xcworkspace`.
4. Select your Apple Development Team and automatic signing for Runner, HiddifyPacketTunnel and HiddifyWidget. Enable the required App Groups and Network Extensions capabilities for the unique identifiers under `shop.aexva.vpn`.
5. Select a connected iPhone and run. VPN connectivity must be tested on a physical device.

The `aexva://import/v1/<base64url>` link accepts only HTTPS endpoints at sub.aexva.shop, uses an AEXVA v2 format selector, and retains per-host HWID. Ordinary remote subscriptions keep the upstream fallback logic. V2 requires the corresponding panel change, native export opt-in and SINGBOX response rule; native-disabled customers are **not supported yet**. The header is not client authentication.

Before release: verify the exact core binary and all protocols on-device, icon rendering and signing, revise privacy/support/telemetry endpoints, and finish Android/desktop branding. Existing upstream schemes retained for widget and import compatibility.
