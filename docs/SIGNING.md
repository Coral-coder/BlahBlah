# iOS signing

iOS builds sign with Xcode's automatic cloud signing through the App Store Connect API key, in
`.github/workflows/ios-testflight.yml` (see [TESTFLIGHT.md](TESTFLIGHT.md)).

The old Fastlane setup is gone: its `bootstrap_cert` lane and the **Bootstrap iOS signing**
workflow revoked every distribution certificate on the account before minting a new one, which
invalidates other apps' TestFlight builds signed with those certificates. Nothing in this repo
revokes or deletes a certificate now. If the shared distribution certificate ever needs
replacing, use **Rotate distribution certificate** in Dev_deploy_setup, which never revokes
anything.
