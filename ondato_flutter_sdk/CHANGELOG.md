## 3.7.1
- feat: Updated Android to 3.7.1
- feat: Updated iOS to 3.7.1

## 3.7.0
- feat: Updated Android to 3.7.0
- feat: Bumped up AGP version to 9.5.1, Kotlin to 2.3.20.
- feat: Updated iOS to 3.7.0
- **BREAKING**: iOS plugin is distributed with Swift Package Manager only; the CocoaPods podspec was removed. Flutter's Swift Package Manager support must be enabled;
- **BREAKING**: Minimum supported iOS version is 15.0;
- **BREAKING**: `OndatoError` now mirrors the native SDK errors and has the same values on Android and iOS: `badFlowSetup`, `consentDeclined`, `failureExit`, `invalidID`, `unauthorized`, `internalServerError`, `aborted`, `nfcNotSupported`, `recorderFailure`, `tooManyAttempts`, `noAvailableDocumentTypes`, `generic`. The previous platform-specific values were removed;
- feat: `OndatoException` exposes `errorMessage` (same native SDK message on both platforms);
- **BREAKING**: Removed `OndatoIosAppearance` and `OndatoServiceConfiguration.appearance`, which had no effect; use `jsonConfiguration` for theming on both platforms;
- fix(iOS): `showNoNetworkScreen`, `switchPrimaryButtonsDisplay` and `loggingLevel` are now applied;
- fix(iOS): an invalid `jsonConfiguration` now makes `init` fail with a `PlatformException` instead of being silently ignored;

## 3.6.3
- feat: Updated Android to 3.6.3
- feat: Updated iOS to 3.6.3

## 3.6.2
- feat: Updated Android to 3.6.2
- feat: Updated iOS to 3.6.2

## 3.6.0
- feat: Updated Android to 3.6.0
- feat: Updated iOS to 3.6.0

## 3.5.0
- feat: Updated Android to 3.5.0
- feat: Updated iOS to 3.5.0
- feat: Updated minimum supported SDK version to Flutter 3.44/Dart 3.12.
- feat: Migrated to built-in Kotlin

## 3.4.0
- feat: Updated Android to 3.4.0
- feat: Updated iOS to 3.2.3

## 3.3.0
- feat: Updated Android to 3.3.0
- feat: Updated iOS to 3.2.1

## 3.2.0
- feat: Updated Android to 3.2.0
- feat: Updated iOS to 3.2.0

## 3.1.0
- feat: Updated Android to 3.1.0
- feat: Updated iOS to 3.1.0

## 3.0.10
- feat: Updated iOS to 3.0.10

## 3.0.9
- feat: Updated Android to 3.0.9
- feat: Updated iOS to 3.0.9

## 3.0.7
- feat: Updated Android to 3.0.7
- feat: Updated iOS to 3.0.7

## 2.6.7
- feat: Updated Android to 2.6.7
- feat: Updated iOS to 2.6.7

## 2.6.6
- feat: Updated Android to 2.6.6
- feat: Updated iOS to 2.6.6

## 2.6.5
- feat: Updated Android to 2.6.5
- feat: Updated iOS to 2.6.5

## 2.6.2
- feat: Updated Android to 2.6.3
- feat: Updated Flutter and Gradle dependencies to latest available versions

## 2.6.1
- feat: Updated Android to 2.6.1

## 2.6.0
- feat: Updated Android to 2.6.0
- feat: Updated iOS to 2.6.0
- refactor: separated screen recorder package from core, in order to use it a new explicit import of the package needs to be done
- refactor: separated NFC tag scanning package from core, in order to use it a new explicit import of the package needs to be done 
- feat: raised Android compile SDK to API 34
- feat: upgraded Gradle to 8.1

## 2.5.3
- feat: Update Android to 2.5.13

## 2.5.2
- feat: Update iOS to 2.5.11

## 2.5.1
- feat: Enable NFC support for Android

## 2.5.0
- fix: Fix Android build error

## 0.7.0
- feat: Ondato iOS SDK updated to 2.5.10
- feat: Ondato Android SDK updated to 2.5.11

## 0.6.0
- feat: Ondato iOS SDK updated to 2.5.7
- feat: Handle a broader range of iOS exceptions

## 0.5.0
- feat: Ondato Android SDK updated to 2.5.4 and iOS SDKs updated to 2.5.2 version;
- fix: `OndatoException` now has additional fields which are corresponding to the error fields in the native Ondato SDK;

## 0.3.0

- **BREAKING**: refactor: removed deprecated `AccessToken` from `OndataCredentials`;
- **BREAKING**: refactor: removed deprecated `OndataCredentials`;
- **BREAKING**: refactor: `identificationId` was added directly into `OndatoServiceConfiguration`;
- **BREAKING**: refactor: removed deprecated `showConsentScreen` from `OndatoFlowConfiguration`;
- **BREAKING**: refactor: removed deprecated `showSelfieAndDocumentScreen` from `OndatoFlowConfiguration`;
- **BREAKING**: refactor: removed deprecated `showSuccessWindow` from `OndatoFlowConfiguration`;
- **BREAKING**: refactor: removed deprecated `ignoreLivenessErrors` from `OndatoFlowConfiguration`;
- **BREAKING**: refactor: removed deprecated `ignoreVerificationErrors` from `OndatoFlowConfiguration`;
- **BREAKING**: refactor: removed deprecated `recordProcess` from `OndatoFlowConfiguration`;
- **BREAKING**: refactor: removed deprecated `regularFontName` from `OndatoIosAppearance`;
- **BREAKING**: refactor: removed deprecated `mediumFontName` from `OndatoIosAppearance`;
- **BREAKING**: refactor: removed deprecated `logoImageBase64` from `OndatoIosAppearance`;
- fix: `OndatoFlowDelegate` made as strong referance in plugin for a fix on unresponding callbacks in iOS Plugin;
- feat: Ondato Android SDK updated to 2.1.3 and iOS SDKs updated to 2.1.5 version;
- **BREAKING**: Plugin now supports iOS 13 and up, due to iOS Ondato SDK increasing the deployment target;

## 0.1.0-nullsafety-1

Migrated to sound null safety;
Updated README.md file;

## 0.0.2

Updated for 1.6.9 Android and iOS SDK handling.

## 0.0.1

Initial release
