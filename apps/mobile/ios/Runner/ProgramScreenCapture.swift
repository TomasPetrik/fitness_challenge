import Flutter
import UIKit

/// Capture detection for the owned training-plan tab (black mask is drawn in Flutter).
final class ProgramScreenCapture: NSObject, FlutterStreamHandler {
    static let shared = ProgramScreenCapture()

    private var eventSink: FlutterEventSink?
    private var guardEnabled = false
    private var observers: [NSObjectProtocol] = []

    func attach(messenger: FlutterBinaryMessenger) {
        let methodChannel = FlutterMethodChannel(
            name: "com.petrixon.fch/program_screen_capture",
            binaryMessenger: messenger
        )
        methodChannel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else {
                result(nil)
                return
            }
            switch call.method {
            case "setEnabled":
                let enabled = call.arguments as? Bool ?? false
                self.setGuardEnabled(enabled)
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        let eventChannel = FlutterEventChannel(
            name: "com.petrixon.fch/program_screen_capture/events",
            binaryMessenger: messenger
        )
        eventChannel.setStreamHandler(self)
    }

    private func setGuardEnabled(_ enabled: Bool) {
        guardEnabled = enabled
        if enabled {
            startObserving()
            emitCaptureState()
        } else {
            stopObserving()
            emit(map: ["screenCaptured": false, "screenshotTaken": false])
        }
    }

    private func startObserving() {
        stopObserving()
        let center = NotificationCenter.default
        observers.append(
            center.addObserver(
                forName: UIScreen.capturedDidChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.emitCaptureState()
            }
        )
        observers.append(
            center.addObserver(
                forName: UIApplication.userDidTakeScreenshotNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                guard let self = self, self.guardEnabled else { return }
                self.emit(map: [
                    "screenCaptured": UIScreen.main.isCaptured,
                    "screenshotTaken": true,
                ])
            }
        )
    }

    private func stopObserving() {
        for token in observers {
            NotificationCenter.default.removeObserver(token)
        }
        observers.removeAll()
    }

    private func emitCaptureState() {
        guard guardEnabled else { return }
        emit(map: [
            "screenCaptured": UIScreen.main.isCaptured,
            "screenshotTaken": false,
        ])
    }

    private func emit(map: [String: Bool]) {
        eventSink?(map)
    }

    // MARK: - FlutterStreamHandler

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        eventSink = events
        if guardEnabled {
            emitCaptureState()
        }
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }
}