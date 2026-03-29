import Foundation
import Combine
import Carbon.HIToolbox

/// Central coordinator: ties together hinge sensor, bellows physics, audio engine, and keyboard input.
final class HarmoniumViewModel: ObservableObject {
    // MARK: - Published State
    @Published var currentAngle: Double = 90.0
    @Published var angularVelocity: Double = 0.0
    @Published var pressure: Double = 0.0
    @Published var currentOctave: Int = 4
    @Published var activeNotes: Set<UInt8> = []
    @Published var isDroneOn: Bool = false
    @Published var isAirValveOpen: Bool = false
    @Published var isSensorAvailable: Bool = false
    @Published var showDebugInfo: Bool = false
    @Published var bellowsOpenAmount: Double = 0.0  // For visual indicator

    // MARK: - Components
    let hingeMonitor = HingeMonitor()
    let audioEngine = AudioEngine()
    let bellows = BellowsModel()
    var noteMapper = NoteMapper()
    let velocityCalc = VelocityCalculator()

    private var updateTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    private var lastUpdateTime = Date()

    // Drone note: Sa = C at current octave
    private var droneNote: UInt8 { UInt8((currentOctave + 1) * 12) }
    private var activeDroneNote: UInt8?

    // Track which keyCodes are currently pressed (to map back to notes for release)
    private var heldKeys: [UInt16: UInt8] = [:]

    init() {
        // Observe sensor availability
        hingeMonitor.$isSensorAvailable
            .receive(on: DispatchQueue.main)
            .assign(to: &$isSensorAvailable)

        audioEngine.start()
        startUpdateLoop()

        // Start hinge monitoring after a brief delay to let detection finish
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.hingeMonitor.startMonitoring()
        }
    }

    func stop() {
        updateTimer?.invalidate()
        hingeMonitor.stopMonitoring()
        // Release all notes
        for note in activeNotes {
            audioEngine.noteOff(note: note)
        }
        if let dn = activeDroneNote {
            audioEngine.noteOff(note: dn)
        }
        audioEngine.stop()
    }

    // MARK: - Update Loop (30 Hz)

    private func startUpdateLoop() {
        lastUpdateTime = Date()
        updateTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            self?.update()
        }
    }

    private func update() {
        let now = Date()
        let dt = now.timeIntervalSince(lastUpdateTime)
        lastUpdateTime = now

        var airflow: Double

        if isSensorAvailable {
            // Hinge mode: compute airflow from angular velocity within active range
            let angle = hingeMonitor.currentAngle
            let velocity = hingeMonitor.angularVelocity
            currentAngle = angle
            angularVelocity = velocity
            airflow = velocityCalc.airflow(angle: angle, angularVelocity: velocity)
        } else {
            // Fallback mode: spacebar acts as bellows pump
            airflow = isAirValveOpen ? 1.0 : 0.0
            currentAngle = 90.0
            angularVelocity = isAirValveOpen ? 40.0 : 0.0
        }

        // Update bellows physics
        bellows.update(airflow: airflow, activeNoteCount: activeNotes.count + (isDroneOn ? 1 : 0), deltaTime: dt)
        pressure = bellows.pressure

        // Visual bellows indicator
        bellowsOpenAmount = bellows.expression()

        // Update audio expression and filter
        let expr = bellows.expression()
        let midiExpr = velocityCalc.midiExpression(from: expr)
        audioEngine.updateExpression(midiExpr)
        audioEngine.updateFilter(pressure: expr)

        // If pressure drops to near zero, silence all notes
        if expr < 0.01 && !activeNotes.isEmpty {
            // Don't release the keys — just cut expression to 0
            // Notes will resume when bellows pump again
        }
    }

    // MARK: - Keyboard Input

    func keyDown(keyCode: UInt16) {
        // Octave controls
        if keyCode == UInt16(kVK_ANSI_Z) {
            changeOctave(by: -1)
            return
        }
        if keyCode == UInt16(kVK_ANSI_X) {
            changeOctave(by: 1)
            return
        }

        // Drone toggle (Tab)
        if keyCode == UInt16(kVK_Tab) {
            toggleDrone()
            return
        }

        // Air valve / spacebar fallback
        if keyCode == UInt16(kVK_Space) {
            isAirValveOpen = true
            // Instantly pressurize so notes play immediately
            bellows.pressure = max(bellows.pressure, 0.85)
            return
        }

        // Grave accent (`) toggle debug info
        if keyCode == UInt16(kVK_ANSI_Grave) {
            showDebugInfo.toggle()
            return
        }

        // Note keys
        if let note = noteMapper.midiNote(for: keyCode) {
            guard !activeNotes.contains(note) else { return }
            heldKeys[keyCode] = note
            activeNotes.insert(note)
            let expr = bellows.expression()
            let vel = max(1, velocityCalc.midiVelocity(from: expr))
            // Push expression and filter immediately — don't wait for 30Hz tick
            audioEngine.updateExpression(velocityCalc.midiExpression(from: expr))
            audioEngine.updateFilter(pressure: expr)
            audioEngine.noteOn(note: note, velocity: vel)
        }
    }

    func keyUp(keyCode: UInt16) {
        // Air valve release
        if keyCode == UInt16(kVK_Space) {
            isAirValveOpen = false
            return
        }

        // Note release
        if let note = heldKeys.removeValue(forKey: keyCode) {
            activeNotes.remove(note)
            audioEngine.noteOff(note: note)
        }
    }

    // MARK: - Octave & Drone

    private func changeOctave(by delta: Int) {
        let newOctave = currentOctave + delta
        guard newOctave >= 1 && newOctave <= 7 else { return }

        // Release all current notes
        for note in activeNotes {
            audioEngine.noteOff(note: note)
        }
        activeNotes.removeAll()
        heldKeys.removeAll()

        // Update drone if active
        let droneWasOn = isDroneOn
        if droneWasOn { stopDrone() }

        currentOctave = newOctave
        noteMapper.baseOctave = newOctave

        if droneWasOn { startDrone() }
    }

    private func toggleDrone() {
        if isDroneOn {
            stopDrone()
        } else {
            startDrone()
        }
        isDroneOn.toggle()
    }

    private func startDrone() {
        let note = droneNote
        activeDroneNote = note
        audioEngine.noteOn(note: note, velocity: 80)
    }

    private func stopDrone() {
        if let note = activeDroneNote {
            audioEngine.noteOff(note: note)
            activeDroneNote = nil
        }
    }
}
