import ActivityKit
import AVFoundation
import Flutter
import HealthKit
import UIKit

/// Keeps an iOS training running with a workout session and a Live Activity.
final class TrainingRuntime: NSObject {
    static let shared = TrainingRuntime()

    private let healthStore = HKHealthStore()
    private var workout: Any?
    private var channel: FlutterMethodChannel?
    private var liveActivity: Any?

    func attach(messenger: FlutterBinaryMessenger) {
        let methodChannel = FlutterMethodChannel(
            name: "com.petrixon.fch/training_runtime",
            binaryMessenger: messenger
        )
        channel = methodChannel
        methodChannel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else {
                result(nil)
                return
            }
            let args = call.arguments as? [String: Any]
            let title = args?["title"] as? String ?? "Training"
            let body = args?["body"] as? String ?? ""
            let time = args?["time"] as? String ?? body
            switch call.method {
            case "start":
                self.start(title: title, time: time)
                result(nil)
            case "update":
                self.update(title: title, time: time)
                result(nil)
            case "stop":
                self.stop()
                result(nil)
            case "setKeepScreenOn":
                let enabled = args?["enabled"] as? Bool ?? false
                self.setKeepScreenOn(enabled)
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    func start(title: String, time: String) {
        activateAudio()
        showLiveActivity(title: title, time: time, create: true)
        startWorkout()
    }

    func update(title: String, time: String) {
        showLiveActivity(title: title, time: time, create: false)
    }

    func stop() {
        endWorkout()
        endLiveActivity()
        deactivateAudio()
        setKeepScreenOn(false)
    }

    private func setKeepScreenOn(_ enabled: Bool) {
        if Thread.isMainThread {
            UIApplication.shared.isIdleTimerDisabled = enabled
            return
        }
        DispatchQueue.main.sync {
            UIApplication.shared.isIdleTimerDisabled = enabled
        }
    }

    private func activateAudio() {
        let audio = AVAudioSession.sharedInstance()
        try? audio.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? audio.setActive(true)
    }

    private func deactivateAudio() {
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    private func startWorkout() {
        guard workout == nil, HKHealthStore.isHealthDataAvailable() else {
            return
        }
        guard #available(iOS 26.0, *) else {
            return
        }
        let share: Set<HKSampleType> = [HKWorkoutType.workoutType()]
        healthStore.requestAuthorization(toShare: share, read: []) { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.beginWorkoutSession()
            }
        }
    }

    @available(iOS 26.0, *)
    private func beginWorkoutSession() {
        guard workout == nil else {
            return
        }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .traditionalStrengthTraining
        configuration.locationType = .indoor
        do {
            let session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            session.delegate = self
            workout = session
            session.startActivity(with: Date())
        } catch {
            workout = nil
        }
    }

    private func endWorkout() {
        if #available(iOS 26.0, *) {
            (workout as? HKWorkoutSession)?.end()
        }
        workout = nil
    }

    private func showLiveActivity(title: String, time: String, create: Bool) {
        guard #available(iOS 16.2, *) else {
            return
        }
        let state = TrainingAttributes.ContentState(title: title, time: time)
        if let activity = liveActivity as? Activity<TrainingAttributes> {
            Task {
                await activity.update(ActivityContent(state: state, staleDate: nil))
            }
            return
        }
        guard create else {
            return
        }
        do {
            let activity = try Activity.request(
                attributes: TrainingAttributes(name: "Training"),
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
            liveActivity = activity
        } catch {
            liveActivity = nil
        }
    }

    private func endLiveActivity() {
        guard #available(iOS 16.2, *) else {
            liveActivity = nil
            return
        }
        guard let activity = liveActivity as? Activity<TrainingAttributes> else {
            return
        }
        let state = activity.content.state
        Task {
            await activity.end(ActivityContent(state: state, staleDate: nil), dismissalPolicy: .immediate)
        }
        liveActivity = nil
    }
}

@available(iOS 26.0, *)
extension TrainingRuntime: HKWorkoutSessionDelegate {
    func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {}

    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {}
}
