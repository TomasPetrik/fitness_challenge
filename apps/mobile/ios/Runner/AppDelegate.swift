import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    allowMixedAudio()
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(allowMixedAudio),
      name: UIApplication.didBecomeActiveNotification,
      object: nil
    )
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    TrainingRuntime.shared.attach(messenger: engineBridge.applicationRegistrar.messenger())
    ProgramScreenCapture.shared.attach(
      messenger: engineBridge.applicationRegistrar.messenger()
    )
    // Plugins register an exclusive playback session. Restore mixing after that.
    allowMixedAudio()
  }

  /// Playback so timer cues still sound, mixed so Spotify is not interrupted.
  @objc private func allowMixedAudio() {
    try? AVAudioSession.sharedInstance().setCategory(
      .playback,
      mode: .default,
      options: [.mixWithOthers]
    )
  }
}
