# Shipping BlahBlah to TestFlight

BlahBlah uses the same TestFlight workflow as the other apps: Dev_deploy_setup's template
(`templates/ios-testflight` there), installed here as `.github/workflows/ios-testflight.yml`.
It archives the bare React Native app with Xcode 27 on GitHub's `xcode-27` image and uploads it
with `xcodebuild -exportArchive`, signing with Xcode's automatic cloud signing and the App Store
Connect API key. **Nothing in it revokes or deletes a certificate.**

## When it runs

A push to the delivery branch `claude/stoic-newton-or77ao` is read by the commit subject (first line):

| Subject contains | What happens |
|---|---|
| nothing | nothing (a plain push no longer uploads) |
| `*b` | archive and sign only, as a check |
| `*u` | archive and upload to TestFlight, same version, next build number |

Tag the `*u` commit (`git tag v1.4.0`, push the tag with the branch) to upload a new version as
build 1. Running **iOS TestFlight** by hand from the Actions tab always uploads. The build number
is checked against App Store Connect, so it never collides, and the numbers used are committed
back to the branch after an upload.

## Steps before the build

`.github/scripts/pre-build.sh` runs `npm ci`, the content check, vendors the sherpa-onnx
frameworks into `blah-neural-tts`, and runs `pod install` with the New Architecture off. The
workflow then builds `ios/BlahBlah.xcworkspace`.

## Secrets

Copied in by Dev_deploy_setup's **Set up app repo**: `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`,
`APPLE_TEAM_ID`, and optionally `DEV_CERT_P12` / `DEV_CERT_PASSWORD` (reuses one development
certificate instead of Xcode making one per runner). The older `APPSTORE_API_KEY_ID`,
`APPSTORE_ISSUER_ID` and `APPSTORE_API_PRIVATE_KEY` names still work, and the team ID falls back
to `9BQDEVHKJZ` from `fastlane/Appfile`.

## Build and run locally (needs a Mac)

```bash
npm install
bundle install
bundle exec pod install --project-directory=ios
npm run ios          # or open ios/BlahBlah.xcworkspace in Xcode
```
