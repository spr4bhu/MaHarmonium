import Foundation
import Combine

/// Reads MacBook lid angle via pybooklid Python subprocess.
/// Falls back gracefully if sensor is unavailable.
final class HingeMonitor: ObservableObject {
    @Published var currentAngle: Double = 90.0
    @Published var angularVelocity: Double = 0.0
    @Published var isSensorAvailable: Bool = false

    private var activePythonPath: String?
    private var pollTimer: Timer?
    private var lastAngle: Double = 90.0
    private var lastTimestamp: Date = Date()
    private var isUpdating = false

    private var pythonPaths: [String] {
        var paths = [String]()
        // Check for .venv in the app's bundle or working directory first
        if let bundlePath = Bundle.main.resourcePath {
            let bundleVenv = (bundlePath as NSString).deletingLastPathComponent + "/../../../.venv/bin/python3"
            paths.append(bundleVenv)
        }
        let cwd = FileManager.default.currentDirectoryPath
        paths.append(cwd + "/.venv/bin/python3")
        paths.append(contentsOf: [
            "/usr/bin/python3",
            "/usr/local/bin/python3",
            "/opt/homebrew/bin/python3",
            NSString(string: "~/miniconda3/bin/python3").expandingTildeInPath,
            NSString(string: "~/anaconda3/bin/python3").expandingTildeInPath,
            NSString(string: "~/.pyenv/shims/python3").expandingTildeInPath,
        ])
        return paths
    }

    init() {
        detectPython()
    }

    private func detectPython() {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }
            for path in self.pythonPaths {
                if self.testPython(path: path) {
                    DispatchQueue.main.async {
                        self.activePythonPath = path
                        self.isSensorAvailable = true
                    }
                    return
                }
            }
            DispatchQueue.main.async {
                self.isSensorAvailable = false
            }
        }
    }

    private func testPython(path: String) -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = ["-c", "from pybooklid import read_lid_angle; print(read_lid_angle())"]
        process.standardOutput = Pipe()
        process.standardError = Pipe()
        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            return false
        }
    }

    func startMonitoring() {
        guard isSensorAvailable, activePythonPath != nil else { return }
        lastTimestamp = Date()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            self?.readAngle()
        }
    }

    func stopMonitoring() {
        pollTimer?.invalidate()
        pollTimer = nil
    }

    private func readAngle() {
        guard !isUpdating, let pythonPath = activePythonPath else { return }
        isUpdating = true

        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }
            let process = Process()
            let pipe = Pipe()
            process.executableURL = URL(fileURLWithPath: pythonPath)
            process.arguments = ["-c", "from pybooklid import read_lid_angle; print(read_lid_angle())"]
            process.standardOutput = pipe
            process.standardError = Pipe()

            do {
                try process.run()
                process.waitUntilExit()
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                if let str = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
                   let angle = Double(str) {
                    self.updateAngle(angle)
                }
            } catch {}

            self.isUpdating = false
        }
    }

    private func updateAngle(_ newAngle: Double) {
        let now = Date()
        let deltaTime = max(now.timeIntervalSince(lastTimestamp), 0.05)
        let deltaAngle = abs(newAngle - lastAngle)
        let velocity = deltaAngle / deltaTime

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.currentAngle = newAngle
            // Exponential moving average for smoothing
            self.angularVelocity = self.angularVelocity * 0.6 + velocity * 0.4
            self.lastAngle = newAngle
            self.lastTimestamp = now
        }
    }
}
