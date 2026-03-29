import AVFoundation
import AudioToolbox

/// AVAudioEngine wrapper providing harmonium / reed organ sound via General MIDI DLS.
final class AudioEngine {
    private let engine = AVAudioEngine()
    private let sampler = AVAudioUnitSampler()
    private let eq: AVAudioUnitEQ

    /// Whether the engine is running
    var isRunning: Bool { engine.isRunning }

    init() {
        eq = AVAudioUnitEQ(numberOfBands: 1)
        setupChain()
        loadSound()
    }

    private func setupChain() {
        // Signal chain: sampler -> EQ (lowpass) -> mixer -> output
        engine.attach(sampler)
        engine.attach(eq)
        engine.connect(sampler, to: eq, format: nil)
        engine.connect(eq, to: engine.mainMixerNode, format: nil)

        // Configure lowpass EQ band
        let band = eq.bands[0]
        band.filterType = .lowPass
        band.frequency = 20000  // Start wide open
        band.bandwidth = 1.0
        band.bypass = false

        eq.globalGain = 12.0
        engine.mainMixerNode.outputVolume = 1.5
    }

    private func loadSound() {
        // Try to load General MIDI program 20 (Reed Organ) from system DLS
        let dlsPaths = [
            "/System/Library/Components/CoreAudio.component/Contents/Resources/gs_instruments.dls",
            "/Library/Audio/Sounds/Banks/gs_instruments.dls"
        ]

        for path in dlsPaths {
            let url = URL(fileURLWithPath: path)
            guard FileManager.default.fileExists(atPath: path) else { continue }
            do {
                // Program 20 = Reed Organ (GM), bank MSB 0x79 for melodic
                try sampler.loadSoundBankInstrument(
                    at: url,
                    program: 20,
                    bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
                    bankLSB: UInt8(kAUSampler_DefaultBankLSB)
                )
                return
            } catch {
                // Try fallback program 22 (Harmonica)
                do {
                    try sampler.loadSoundBankInstrument(
                        at: url,
                        program: 22,
                        bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
                        bankLSB: UInt8(kAUSampler_DefaultBankLSB)
                    )
                    return
                } catch {}
            }
        }
        // If nothing loaded, sampler will use its default piano sound
    }

    func start() {
        guard !engine.isRunning else { return }
        do {
            try engine.start()
        } catch {
            print("AudioEngine failed to start: \(error)")
        }
    }

    func stop() {
        engine.stop()
    }

    // MARK: - Note Control

    func noteOn(note: UInt8, velocity: UInt8, channel: UInt8 = 0) {
        sampler.startNote(note, withVelocity: velocity, onChannel: channel)
    }

    func noteOff(note: UInt8, channel: UInt8 = 0) {
        sampler.stopNote(note, onChannel: channel)
    }

    // MARK: - Expression & Filter

    /// Send MIDI CC11 (Expression) to control dynamic volume
    func updateExpression(_ value: UInt8, channel: UInt8 = 0) {
        sampler.sendController(11, withValue: value, onChannel: channel)
    }

    /// Map normalized pressure (0–1) to lowpass filter cutoff.
    /// Low pressure = muffled (400 Hz), high pressure = bright (10 kHz).
    func updateFilter(pressure: Double) {
        let minFreq: Double = 1200.0
        let maxFreq: Double = 10000.0
        let clamped = max(0, min(1, pressure))
        // Logarithmic interpolation for natural-sounding filter sweep
        let freq = minFreq * pow(maxFreq / minFreq, clamped)
        eq.bands[0].frequency = Float(freq)
    }

    /// Send MIDI CC64 (Sustain pedal)
    func setSustain(_ on: Bool, channel: UInt8 = 0) {
        sampler.sendController(64, withValue: on ? 127 : 0, onChannel: channel)
    }
}
