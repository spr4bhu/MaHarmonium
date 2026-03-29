import Foundation

/// Maps angular velocity of the lid hinge to MIDI velocity and expression values.
/// Active range is 85°–115° — the laptop barely needs to move.
struct VelocityCalculator {
    /// Minimum angular velocity (deg/s) to register as airflow
    let minThreshold: Double = 0.3
    /// Maximum angular velocity (deg/s) for full expression
    let maxThreshold: Double = 30.0
    /// Lower bound of active hinge angle range
    let angleMin: Double = 70.0
    /// Upper bound of active hinge angle range
    let angleMax: Double = 130.0

    /// Returns a normalized airflow value 0.0–1.0 based on angular velocity,
    /// only if the angle is within the active range.
    func airflow(angle: Double, angularVelocity: Double) -> Double {
        // Only produce airflow when lid is in the active range
        guard angle >= angleMin && angle <= angleMax else { return 0.0 }
        guard angularVelocity >= minThreshold else { return 0.0 }

        let clamped = min(angularVelocity, maxThreshold)
        let normalized = (clamped - minThreshold) / (maxThreshold - minThreshold)
        // Slight exponential curve for more expressive control
        return pow(normalized, 0.7)
    }

    /// Convert normalized airflow (0–1) to MIDI velocity (0–127)
    func midiVelocity(from airflow: Double) -> UInt8 {
        guard airflow > 0 else { return 0 }
        return UInt8(max(1, min(127, Int(airflow * 127.0))))
    }

    /// Convert normalized airflow (0–1) to MIDI CC value (0–127)
    func midiExpression(from airflow: Double) -> UInt8 {
        return UInt8(min(127, Int(airflow * 127.0)))
    }
}
