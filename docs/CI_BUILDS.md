# Prototype CI builds

This repository remains an independent, unofficial educational prototype. It is not affiliated with, endorsed by, or operated by GCash or its owner. Use fictional/demo data only. Do not collect real credentials, OTPs, payment details, or account information.

## Automated builds

The GitHub Actions workflow at `.github/workflows/prototype-ci.yml` runs on pushes to `master` and `prototype/**`, pull requests targeting `master`, and manual dispatch.

The workflow intentionally uses Flutter **3.7.12** (Dart 2.19) because the current `pubspec.yaml` constrains Dart to `>=2.18.6 <3.0.0`. It does not upgrade the app's SDK constraint or dependencies.

Successful runs publish two downloadable artifacts:

- **gcash-prototype-android-apk** — Android debug APK for local evaluation. It is not a production-signed release.
- **gcash-prototype-web** — Flutter web release bundle.

## Download the builds

1. Open the repository's **Actions** tab.
2. Select **Prototype CI — Android APK and Web**.
3. Open the latest successful run.
4. Download the APK or Web artifact under **Artifacts**.
5. Extract the Web ZIP and serve its contents with a static web server.

The web build uses `/gcash_app_clone/` as its base path for a future GitHub Pages deployment from this repository. The workflow uploads the web bundle as an artifact; it does not change repository Pages settings or publish a public site automatically.

## Current scope

This first CI milestone validates dependency resolution, static analysis, Android compilation, and Web compilation. Existing application screens and source files are left unchanged. The legacy widget test is not run in this initial pipeline because it is still the default Flutter counter-template test, while `lib/main.dart` launches the app's splash/login flow. A matching app smoke test should replace it before enabling automated test execution.

## Product-design proposal

Future changes should retain familiar navigation patterns while improving clarity, accessibility, transaction search, and security explanations. All balances, transaction histories, and user identities in demonstrations must be synthetic.
