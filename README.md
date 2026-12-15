# YOUSEF TERMINAL

A native SwiftUI, Arabic-first developer workspace for iPhone.

## Current interface
- Native iOS dark UI with Arabic right-to-left navigation
- Local-first dashboard, terminal console, file browser and settings
- On-device command history persisted with UserDefaults
- App-sandbox file operations: `pwd`, `ls`, `mkdir`, `touch`, `cat`, and `write`
- Safe built-in command interpreter; no arbitrary shell execution

## iOS sandbox note
This is a local workspace inside the app's Documents directory, not a full Linux distribution. It does not provide root access, arbitrary process execution, package managers, or unrestricted access to other apps' files. SSH and remote execution are not included yet.

## Build without a Mac
1. Open the repository's **Actions** tab.
2. Choose **Build iOS IPA** and select **Run workflow**, or push to `main`.
3. Download the `YousefTerminal-unsigned-ipa` artifact from the completed run. Manual workflow runs also publish a prerelease asset.

The IPA is unsigned. Install it using a sideloading tool with a valid Apple signing/provisioning setup, such as AltStore or SideStore. This workflow does not bypass Apple's signing requirements.

## Build locally (macOS)
Install Xcode and XcodeGen, then run:

```sh
xcodegen generate
xcodebuild -project YousefTerminal.xcodeproj -scheme YousefTerminal -sdk iphoneos -configuration Release CODE_SIGNING_ALLOWED=NO
```
