# YOUSEF TERMINAL

A native SwiftUI terminal-style developer workspace for iPhone.

## Features in v1
- Premium dark interface with Arabic/English-friendly layout
- Interactive command console with a safe built-in command interpreter
- Command history and quick command chips
- Dashboard, tools and settings tabs
- GitHub Actions workflow that builds an **unsigned IPA** on macOS

## Important iOS limitation
iOS apps run in a sandbox. This app does not provide a general Linux shell, root access, package manager, or arbitrary process execution. The built-in console currently implements a small set of app-local demonstration commands. SSH and remote host execution are not enabled in this initial version.

## Build without a Mac
1. Open the repository's **Actions** tab.
2. Enable GitHub Actions if prompted.
3. Run **Build iOS IPA** using **Run workflow**, or push a commit.
4. Download the `YousefTerminal-unsigned-ipa` artifact from the completed run.

The generated IPA is unsigned. Install it using a sideloading tool that signs apps with your Apple Account (for example, AltStore or SideStore). A valid signing/provisioning setup is required; this workflow does not bypass Apple's signing requirements.

## Build locally (macOS)
Install Xcode and XcodeGen, then:

```sh
xcodegen generate
xcodebuild -project YousefTerminal.xcodeproj -scheme YousefTerminal -sdk iphoneos -configuration Release CODE_SIGNING_ALLOWED=NO
```

## License
Personal project. Add a license before redistributing.
