import SwiftUI
import AVFoundation

@main
struct PhoneListenerApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

@MainActor
final class Listener: ObservableObject {
    @Published var running = false
    @Published var status = "Stopped"
    @Published var boost: Float = 0 { didSet { eq.globalGain = boost } }

    private let engine = AVAudioEngine()
    private let eq = AVAudioUnitEQ(numberOfBands: 0)

    init() {
        engine.attach(eq)
        // Stop if the headphones disconnect, to avoid loud feedback.
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification, object: nil, queue: .main
        ) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
            if raw == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue {
                Task { @MainActor in self?.stop() }
            }
        }
    }

    func start() async {
        guard await AVAudioApplication.requestRecordPermission() else {
            status = "Allow microphone access in Settings"
            return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            // A2DP only: headphones play the sound, the iPhone mic records it.
            try session.setCategory(.playAndRecord, mode: .default, options: [.allowBluetoothA2DP])
            try session.setPreferredIOBufferDuration(0.005)
            try session.setActive(true)
            if let mic = session.availableInputs?.first(where: { $0.portType == .builtInMic }) {
                try session.setPreferredInput(mic)
            }

            let speakers: [AVAudioSession.Port] = [.builtInSpeaker, .builtInReceiver]
            if session.currentRoute.outputs.contains(where: { speakers.contains($0.portType) }) {
                status = "Connect your headphones first"
                try session.setActive(false)
                return
            }

            let format = engine.inputNode.outputFormat(forBus: 0)
            engine.connect(engine.inputNode, to: eq, format: format)
            engine.connect(eq, to: engine.mainMixerNode, format: format)
            try engine.start()
            running = true
            status = "Listening"
        } catch {
            status = "Error: \(error.localizedDescription)"
        }
    }

    func stop() {
        engine.stop()
        try? AVAudioSession.sharedInstance().setActive(false)
        running = false
        status = "Stopped"
    }
}

struct ContentView: View {
    @StateObject private var listener = Listener()

    var body: some View {
        VStack(spacing: 30) {
            Text(listener.status)
            Button(listener.running ? "Stop" : "Start") {
                if listener.running { listener.stop() }
                else { Task { await listener.start() } }
            }
            .font(.largeTitle)
            .buttonStyle(.borderedProminent)
            VStack {
                Text("Boost: \(Int(listener.boost)) dB")
                Slider(value: $listener.boost, in: 0...24, step: 1)
            }
        }
        .padding()
    }
}
