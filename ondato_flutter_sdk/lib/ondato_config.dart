enum OndatoEnvironment { test, live }

enum OndatoLanguage {
  en,
  lt,
  sq,
  bg,
  ca,
  zh,
  hr,
  cs,
  da,
  nl,
  et,
  fi,
  fr,
  de,
  el,
  hu,
  it,
  ko,
  lv,
  pl,
  ptPT,
  ptBR,
  ro,
  ru,
  sk,
  sl,
  es,
  sv,
  th,
  uk,
  vi,
}

enum OndatoLoggingLevel { error, info, debug, verbose }

extension OndatoEnvironmentExt on OndatoEnvironment {
  String? toMap() => this.toString().split('.').elementAt(1);
}

extension OndatoLanguageExt on OndatoLanguage {
  String? toMap() => this.toString().split('.').elementAt(1);
}

extension OndatoLoggingLevelExt on OndatoLoggingLevel {
  String? toMap() => this.toString().split('.').elementAt(1);
}

class OndatoServiceConfiguration {
  final String identificationId;
  final String? jsonConfiguration;
  final OndatoEnvironment mode;
  final OndatoLanguage language;
  final OndatoFlowConfiguration? flowConfiguration;
  final OndatoLoggingLevel loggingLevel;

  OndatoServiceConfiguration({
    required this.identificationId,
    this.jsonConfiguration,
    this.flowConfiguration,
    this.mode = OndatoEnvironment.test,
    this.language = OndatoLanguage.en,
    this.loggingLevel = OndatoLoggingLevel.error,
  });

  Map<String, dynamic> toMap() {
    return {
      'flowConfiguration': flowConfiguration?.toMap(),
      'mode': mode.toMap(),
      'language': language.toMap(),
      'identificationId': identificationId,
      'loggingLevel': loggingLevel.toMap(),
      'jsonConfiguration': jsonConfiguration,
    };
  }
}

class OndatoFlowConfiguration {
  // Skip registration step for driver's license
  bool skipRegistrationIfDriverLicense;

  // Show no network screen when there are Internet issues
  bool showNoNetworkScreen;

  // Should disable PDF file type upload for proof-of-address step
  bool disablePdfFileUpload;

  // Should switch primary and secondary buttons places
  bool switchPrimaryButtonsDisplay;

  OndatoFlowConfiguration({
    this.skipRegistrationIfDriverLicense = false,
    this.showNoNetworkScreen = true,
    this.disablePdfFileUpload = false,
    this.switchPrimaryButtonsDisplay = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'skipRegistrationIfDriverLicense': skipRegistrationIfDriverLicense,
      'showNoNetworkScreen': showNoNetworkScreen,
      'disablePdfFileUpload': disablePdfFileUpload,
      'switchPrimaryButtonsDisplay': switchPrimaryButtonsDisplay,
    };
  }

  factory OndatoFlowConfiguration.fromMap(Map<String, dynamic> map) {
    return OndatoFlowConfiguration(
      skipRegistrationIfDriverLicense: map['skipRegistrationIfDriverLicense'],
      showNoNetworkScreen: map['showNoNetworkScreen'],
      disablePdfFileUpload: map['disablePdfFileUpload'],
      switchPrimaryButtonsDisplay: map['switchPrimaryButtonsDisplay'],
    );
  }
}

class OndatoException implements Exception {
  OndatoError? error;
  String? identificationId;
  final String? errorMessage;

  OndatoException._(this.identificationId, this.error, this.errorMessage);

  /// [error] is what the native plugin reports: the case name on iOS (e.g. `aborted`)
  /// and the SDK error message on Android (e.g. `User has aborted the process`).
  factory OndatoException(String? identificationId, Object? error) {
    final raw = error?.toString();
    final known = OndatoError._from(raw);

    // A known case: use its standard SDK message.
    if (known != null) {
      return OndatoException._(identificationId, known, known.message);
    }

    // An unknown case: report it as generic, but keep the native text so nothing is lost.
    String message = OndatoError.generic.message;
    if (raw != null && raw.isNotEmpty) {
      message = raw;
    }
    return OndatoException._(identificationId, OndatoError.generic, message);
  }

  @override
  String toString() =>
      'OndatoException(error: ${error?.name}, identificationId: $identificationId)';
}

/// Mirrors the native Ondato SDK error cases (iOS `OndatoServiceError`, Android `OndatoError`).
/// [message] matches the native SDK message on both platforms.
enum OndatoError {
  badFlowSetup('The setup has no steps or is misconfigured'),
  consentDeclined('User has declined consent'),
  failureExit('Process failed by rejection'),
  invalidID('Invalid session ID or access token provided'),
  unauthorized('Session ID does not have access to this resource'),
  internalServerError('Internal server error'),
  aborted('User has aborted the process'),
  nfcNotSupported('NFC is not supported in NFC mandatory or optional mode'),
  recorderFailure('Screen recorder cannot be started on the device'),
  tooManyAttempts(
    'Number of max attempts reached when trying to authenticate face',
  ),
  noAvailableDocumentTypes('The setup has no available document types'),
  generic('Unknown error');

  const OndatoError(this.message);

  final String message;

  /// Resolves a native error by case name or by SDK message; returns null for unknown values.
  static OndatoError? _from(String? value) {
    for (final error in values) {
      if (error.name == value || error.message == value) return error;
    }
    return null;
  }
}
