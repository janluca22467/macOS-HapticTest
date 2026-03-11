import SwiftUI
import AppKit

struct ContentView: View {
    @State private var bpm: Double = 60
    @State private var isPulsing: Bool = false
    @State private var pulseTimer: Timer? = nil
    @State private var customInterval: Double = 0.5
    @State private var strength: Int = 1
    @State private var morseText: String = ""
    @State private var heartbeatTimer: Timer? = nil

    func performAlignmentHaptic() {
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }

    func performLevelChangeHaptic() {
        NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
    }

    func performGenericHaptic() {
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
    }

    func startPulse() {
        stopPulse()
        let interval = 60.0 / bpm
        pulseTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            performGenericHaptic()
        }
        isPulsing = true
    }

    func stopPulse() {
        pulseTimer?.invalidate()
        pulseTimer = nil
        isPulsing = false
    }

    func playHapticWithStrength() {
        let count = max(1, min(strength, 10))
        for i in 0..<count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.02) {
                performGenericHaptic()
            }
        }
    }

    func startCustomHaptic() {
        stopCustomHaptic()
        pulseTimer = Timer.scheduledTimer(withTimeInterval: customInterval, repeats: true) { _ in
            playHapticWithStrength()
        }
    }

    func stopCustomHaptic() {
        pulseTimer?.invalidate()
        pulseTimer = nil
    }

    func startHeartbeat() {
        stopHeartbeat()
        heartbeatTimer = Timer.scheduledTimer(withTimeInterval: 0.9, repeats: true) { _ in
            performGenericHaptic()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                performLevelChangeHaptic()
            }
        }
    }

    func stopHeartbeat() {
        heartbeatTimer?.invalidate()
        heartbeatTimer = nil
    }

    func playMorse() {
        let morseMap: [Character:String] = [
            "a": ".-","b": "-...","c": "-.-.","d": "-..","e": ".","f": "..-.",
            "g": "--.","h": "....","i": "..","j": ".---","k": "-.-","l": ".-..",
            "m": "--","n": "-.","o": "---","p": ".--.","q": "--.-","r": ".-.",
            "s": "...","t": "-","u": "..-","v": "...-","w": ".--","x": "-..-",
            "y": "-.--","z": "--..","1": ".----","2": "..---","3": "...--",
            "4": "....-","5": ".....","6": "-....","7": "--...","8": "---..","9": "----.","0": "-----"
        ]

        var delay: Double = 0
        for char in morseText.lowercased() {
            guard let code = morseMap[char] else { delay += 0.4; continue }
            for symbol in code {
                if symbol == "." {
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) { performGenericHaptic() }
                    delay += 0.15
                } else if symbol == "-" {
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) { performLevelChangeHaptic() }
                    delay += 0.35
                }
                delay += 0.05
            }
            delay += 0.3
        }
    }

    var body: some View {
        ScrollView {
            let columns = [GridItem(.flexible()), GridItem(.flexible())]
            LazyVGrid(columns: columns, spacing: 20) {

                GroupBox("Basic Haptics") {
                    VStack {
                        Button("Alignment") { performAlignmentHaptic() }
                        Button("Level Change") { performLevelChangeHaptic() }
                        Button("Generic") { performGenericHaptic() }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                }

                GroupBox("Pulse") {
                    VStack {
                        Text("\(Int(bpm)) BPM")
                        Slider(value: $bpm, in: 30...200, step: 1)
                        HStack {
                            Button("Start") { startPulse() }
                            Button("Stop") { stopPulse() }
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                }

                GroupBox("Custom Haptic") {
                    VStack {
                        HStack {
                            Text("Interval")
                            TextField("", value: $customInterval, format: .number)
                                .frame(width: 80)
                        }
                        HStack {
                            Text("Strength")
                            TextField("", value: $strength, format: .number)
                                .frame(width: 80)
                        }
                        HStack {
                            Button("Start") { startCustomHaptic() }
                            Button("Stop") { stopCustomHaptic() }
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                }

                GroupBox("Heartbeat") {
                    HStack {
                        Button("Start") { startHeartbeat() }
                        Button("Stop") { stopHeartbeat() }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                }

                GroupBox("Morse Code") {
                    VStack {
                        TextField("Text", text: $morseText)
                        Button("Play Morse") { playMorse() }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                }

            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
