import Foundation

/// Simulates harmonium bellows physics.
/// Airflow is driven by hinge velocity (rate of lid angle change).
/// No airflow = silence, even if keys are held.
final class BellowsModel: ObservableObject {
    /// Current air pressure in the bellows (0.0–1.0)
    @Published var pressure: Double = 0.0

    /// Rate at which hinge velocity fills the bellows
    let fillRate: Double = 10.0
    /// Air drain per active note per second
    let drainPerNote: Double = 0.04
    /// Natural leak rate when idle
    let naturalLeak: Double = 0.05
    /// Decay speed when no velocity input
    let decayRate: Double = 1.0

    /// Update bellows state based on current airflow and active note count.
    /// Call this at a regular interval (e.g., 30 Hz).
    /// - Parameters:
    ///   - airflow: Normalized airflow from velocity calculator (0–1)
    ///   - activeNoteCount: Number of currently sounding notes
    ///   - deltaTime: Time since last update in seconds
    func update(airflow: Double, activeNoteCount: Int, deltaTime: Double) {
        // Fill from bellows pumping
        let fill = airflow * fillRate * deltaTime

        // Drain from active notes consuming air
        let noteDrain = Double(activeNoteCount) * drainPerNote * deltaTime

        // Natural leak
        let leak = naturalLeak * deltaTime

        // If no airflow, pressure decays more quickly
        let decay = airflow < 0.01 ? pressure * decayRate * deltaTime : 0.0

        pressure = max(0.0, min(1.0, pressure + fill - noteDrain - leak - decay))
    }

    /// Map current pressure to MIDI expression value (0–1).
    /// Uses a slight power curve for more natural feel.
    func expression() -> Double {
        return pow(pressure, 0.8)
    }
}
