import Flutter
import UIKit
import OndatoSDK
import CoreText

public class OndatoFlutterPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {

    private let registrar: FlutterPluginRegistrar
    private var delegate: OndatoFlowDelegate?
    private var logEventChannel: FlutterEventChannel?
    private var logEventSink: FlutterEventSink?
    private var logTimer: Timer?
    private var nextLogIndex = 0

    init(registrar: FlutterPluginRegistrar) {
        self.registrar = registrar
        super.init()
    }

    deinit {
        logTimer?.invalidate()
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "ondato_flutter", binaryMessenger: registrar.messenger())


        let instance = OndatoFlutterPlugin(registrar: registrar)
        registrar.addMethodCallDelegate(instance, channel: channel)
        instance.logEventChannel = FlutterEventChannel(name: "native_logs", binaryMessenger: registrar.messenger())
        instance.logEventChannel?.setStreamHandler(instance)
    }

    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        logTimer?.invalidate()
        logEventSink = events
        nextLogIndex = 0
        emitNewLogs()
        logTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.emitNewLogs()
        }
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        logTimer?.invalidate()
        logTimer = nil
        logEventSink = nil
        return nil
    }

    private func emitNewLogs() {
        guard let logEventSink = logEventSink else { return }
        let logs = OndatoLog.shared.logs
        if nextLogIndex > logs.count {
            nextLogIndex = 0
        }
        guard nextLogIndex < logs.count else { return }

        let newLogs = logs[nextLogIndex...]
        nextLogIndex = logs.count
        for message in newLogs {
            logEventSink(["tag": "OndatoSDK", "message": message, "level": "Native"])
        }
    }

      public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
            case "getPlatformVersion":
                result("iOS " + UIDevice.current.systemVersion)
            case "initialSetup":
                create(call: call, flutterResult: result)
            case "startIdentification":
                startIdentification(flutterResult: result)
            default:
                result(FlutterMethodNotImplemented)
        }

    }

    func create(call:
                FlutterMethodCall, flutterResult: FlutterResult) -> Void {
        guard let args = call.arguments as? [String: Any] else {
            flutterResult(
                FlutterError(
                    code: "invalid_arguments",
                    message: "Expected a configuration map, got \(String(describing: call.arguments))",
                    details: nil
                )
            )
            return
        }
        guard let identificationId : String = args["identificationId"] as? String else {
            flutterResult(false)
            return
        }

        Ondato.sdk.setIdentityVerificationId(identificationId)

        var configuration: OndatoServiceConfiguration = Ondato.sdk.configuration
        let flowConfiguration = args["flowConfiguration"] as? [String: Any]

        // Keys must match `OndatoFlowConfiguration.toMap()` in lib/ondato_config.dart.
        if let flowConfiguration = flowConfiguration {
            var ondatoFlowConfiguration = configuration.flowConfiguration
            ondatoFlowConfiguration.skipRegistrationIfDriverLicense = (flowConfiguration["skipRegistrationIfDriverLicense"] as? Bool) ?? false
            ondatoFlowConfiguration.showTranslationKeys = (flowConfiguration["showTranslationKeys"] as? Bool) ?? false
            ondatoFlowConfiguration.showNoInternetConnectionView = (flowConfiguration["showNoNetworkScreen"] as? Bool) ?? true
            ondatoFlowConfiguration.disablePdfFileUpload = (flowConfiguration["disablePdfFileUpload"] as? Bool) ?? false
            ondatoFlowConfiguration.switchPrimaryButtons = (flowConfiguration["switchPrimaryButtonsDisplay"] as? Bool) ?? false
            ondatoFlowConfiguration.isDemoApplication = (flowConfiguration["enableDemoAppText"] as? Bool) ?? false
            ondatoFlowConfiguration.showComplianceTextDocSelect = (flowConfiguration["enableComplianceText"] as? Bool) ?? false

            configuration.flowConfiguration = ondatoFlowConfiguration;
        }

        // Dart sends the timeout in milliseconds as a string; the iOS SDK expects seconds.
        if let consentTimeout = args["consentTimeout"] as? String,
           let milliseconds = Double(consentTimeout.trimmingCharacters(in: .whitespaces)) {
            configuration.flowConfiguration.termsAgreementButtonTimeout = milliseconds / 1000
        }

        if let jsonConfiguration: String = args["jsonConfiguration"] as? String, !jsonConfiguration.isEmpty {
            do {
                try Ondato.sdk.setWhitelabel(Data(jsonConfiguration.utf8))
            } catch {
                flutterResult(
                    FlutterError(
                        code: "json_configuration_error",
                        message: "Invalid jsonConfiguration: \(error)",
                        details: nil
                    )
                )
                return
            }
        }

        if let mode : String = args["mode"] as? String {
            configuration.mode = mode == "live" ? OndatoEnvironment.live : OndatoEnvironment.test
        }

        // iOS levels are cumulative and named differently: `.info` logs the least,
        // `.debug` adds debug and network logs, `.error` logs everything.
        // iOS has no errors-only level, so Flutter `error` maps to the quietest one.
        if let loggingLevel = args["loggingLevel"] as? String {
            switch loggingLevel {
            case "error", "info":
                OndatoLog.shared.setLogLevel(level: .info)
            case "debug":
                OndatoLog.shared.setLogLevel(level: .debug)
            case "verbose":
                OndatoLog.shared.setLogLevel(level: .error)
            default:
                break
            }
        }

        if let language: String = args["language"] as? String,
           let ondatoLanguage = OndatoSupportedLanguage(identifier: language) {
            OndatoLocalizeHelper.shared.setLangauge(ondatoLanguage)
        }

        if let flowConfiguration = flowConfiguration, (flowConfiguration["useCustomFonts"] as? Bool) == true,
            let customFonts = flowConfiguration["customFonts"] as? [String: Any] {
                do {
                    try applyCustomFonts(customFonts, to: &configuration)
                } catch {
                    flutterResult(
                        FlutterError(
                            code: "font_error",
                            message: "\(error)",
                            details: nil
                        )
                    )
                    return
                }
            }
        
        print("ONDATO PLUGIN: Initialize successful.");
        flutterResult(true)
    }

    func startIdentification(flutterResult: @escaping  FlutterResult) {
        delegate =  {() -> OndatoFlowDelegate in
            class FlowDelegate : OndatoFlowDelegate {
                private let result : FlutterResult
                init(r: @escaping FlutterResult) {
                    self.result = r
                }
                func flowDidSucceed(identificationId: String?) {
                    print("ONDATO PLUGIN: Identification Success!");
                    result(["identificationId": identificationId])
                }

                func flowDidFail(identificationId: String?, error: OndatoServiceError) {
                    print("ONDATO PLUGIN: Identification Failed!");
                    /// Check type of OndatoServiceError and return error message
                    result(
                        [
                            "identificationId": identificationId,
                            "error": Self.errorString(for: error)
                        ]
                    )
                }

                private static func errorString(for error: OndatoServiceError) -> String {
                    switch error {
                    case .badFlowSetup:
                        return "badFlowSetup"
                    case .consentDeclined:
                        return "consentDeclined"
                    case .failureExit:
                        return "failureExit"
                    case .invalidID:
                        return "invalidID"
                    case .unauthorized:
                        return "unauthorized"
                    case .internalServerError:
                        return "internalServerError"
                    case .aborted:
                        return "aborted"
                    case .nfcNotSupported:
                        return "nfcNotSupported"
                    case .recorderFailure:
                        return "recorderFailure"
                    case .tooManyAttempts:
                        return "tooManyAttempts"
                    case .noAvailableDocumentTypes:
                        return "noAvailableDocumentTypes"
                    case .generic:
                        return "generic"
                    @unknown default:
                        return "generic"
                    }
                }
            }

            let flowDelegate = FlowDelegate(r: flutterResult)
            return flowDelegate
        }()

        Ondato.sdk.delegate = delegate
        print("ONDATO PLUGIN: Delegate registered successfully.");

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            guard let presenter = self.currentViewController() else {
                flutterResult(
                    FlutterError(
                        code: "no_presenter",
                        message: "Could not find a UIViewController to present Ondato SDK",
                        details: nil
                    )
                )
                return
            }

            let sdk = Ondato.sdk.instantiateOndatoViewController()
            sdk.modalPresentationStyle = .fullScreen
            presenter.present(sdk, animated: true, completion: nil)
        }
    }

    private func currentViewController() -> UIViewController? {
        if let registrarViewController = registrar.viewController {
            return topMostViewController(from: registrarViewController)
        }

        let rootViewController = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?
            .rootViewController

        return topMostViewController(from: rootViewController)
    }

    private func topMostViewController(
        from rootViewController: UIViewController?
    ) -> UIViewController? {
        if let navigationController = rootViewController as? UINavigationController {
            return topMostViewController(from: navigationController.visibleViewController)
        }

        if let tabBarController = rootViewController as? UITabBarController {
            return topMostViewController(from: tabBarController.selectedViewController)
        }

        if let presentedViewController = rootViewController?.presentedViewController {
            return topMostViewController(from: presentedViewController)
        }

        return rootViewController
    }

    private enum OndatoFontError: Error, CustomStringConvertible {
        case assetNotFound(String)
        case fontNameMissing(String)
        case uiFontNotFound(String)

        var description: String {
            switch self {
            case .assetNotFound(let asset):
                return "Font asset was not found in the Flutter bundle: \(asset)"
            case .fontNameMissing(let asset):
                return "Could not determine the PostScript font name for asset: \(asset). Pass 'name' explicitly."
            case .uiFontNotFound(let name):
                return "UIFont could not load '\(name)'. Use the iOS PostScript font name, not necessarily the Flutter family name."
            }
        }
    }

    private func applyCustomFonts(_ customFonts: [String: Any], to configuration: inout OndatoServiceConfiguration) throws {
        let base = try font(from: customFonts["normal"], defaultSize: 16)
        let heading1 = try font(from: customFonts["heading1"], defaultSize: 24) ?? base?.withSize(24)
        let heading2 = try font(from: customFonts["heading2"], defaultSize: 16) ?? base?.withSize(16)
        let normal = base
        let list = try font(from: customFonts["list"], defaultSize: 16) ?? base?.withSize(16)
        let button = try font(from: customFonts["button"], defaultSize: 16) ?? base?.withSize(16)

        configuration.resources.fonts = OndatoFonts(
            heading1: heading1,
            heading2: heading2,
            normal: normal,
            list: list,
            button: button
        )
    }

    private func font(from value: Any?, defaultSize: CGFloat) throws -> UIFont? {
        guard let spec = value as? [String: Any] else {
            return nil
        }

        let asset = spec["asset"] as? String
        let package = spec["package"] as? String
        let size = cgFloat(spec["size"], defaultValue: defaultSize)

        var fontName = spec["name"] as? String ?? spec["postScriptName"] as? String

        if let asset = asset {
            let url = try registerFlutterFontAsset(asset, package: package)

            // Allows Dart to pass only the asset path for simple .ttf/.otf files.
            if fontName == nil {
                fontName = postScriptName(fromFontAt: url)
            }
        }

        guard let resolvedFontName = fontName else {
            throw OndatoFontError.fontNameMissing(asset ?? "unknown")
        }

        guard let uiFont = UIFont(name: resolvedFontName, size: size) else {
            throw OndatoFontError.uiFontNotFound(resolvedFontName)
        }

        return uiFont
    }

    @discardableResult
    private func registerFlutterFontAsset(_ asset: String, package: String? = nil) throws -> URL {
        let key: String

        if let package = package {
            key = registrar.lookupKey(forAsset: asset, fromPackage: package)
        } else {
            key = registrar.lookupKey(forAsset: asset)
        }

        guard let path = Bundle.main.path(forResource: key, ofType: nil) else {
            throw OndatoFontError.assetNotFound(asset)
        }

        let url = URL(fileURLWithPath: path)

        var error: Unmanaged<CFError>?
        let didRegister = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)

        if !didRegister, let error = error?.takeRetainedValue() {
            print("Font registration warning: \(error)")
        }

        return url
    }

    private func postScriptName(fromFontAt url: URL) -> String? {
        guard
            let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
            let descriptor = descriptors.first,
            let name = CTFontDescriptorCopyAttribute(descriptor, kCTFontNameAttribute) as? String
        else {
            return nil
        }

        return name
    }

    private func cgFloat(_ value: Any?, defaultValue: CGFloat) -> CGFloat {
        if let value = value as? CGFloat {
            return value
        }

        if let value = value as? Double {
            return CGFloat(value)
        }

        if let value = value as? Int {
            return CGFloat(value)
        }

        if let value = value as? NSNumber {
            return CGFloat(truncating: value)
        }

        return defaultValue
    }
}
