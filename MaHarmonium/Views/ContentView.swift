import SwiftUI
import Carbon.HIToolbox

struct ContentView: View {
    @EnvironmentObject var vm: HarmoniumViewModel

    var body: some View {
        ZStack {
            // Rich wood background with subtle grain texture
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "3B2218"), Color(hex: "241008"), Color(hex: "1A0A04")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Subtle wood grain overlay
                Canvas { context, size in
                    for i in stride(from: 0, to: size.width, by: 12) {
                        let opacity = Double.random(in: 0.02...0.06)
                        let path = Path { p in
                            p.move(to: CGPoint(x: i, y: 0))
                            p.addLine(to: CGPoint(x: i + CGFloat.random(in: -3...3), y: size.height))
                        }
                        context.stroke(path, with: .color(.white.opacity(opacity)), lineWidth: 1)
                    }
                }
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top ornamental border
                OrnamentalBorder()
                    .frame(height: 3)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                // Header
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("MaHarmonium")
                            .font(.system(size: 30, weight: .bold, design: .serif))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "F5DEB3"), Color(hex: "D4A050"), Color(hex: "F5DEB3")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        Text("Virtual Reed Organ")
                            .font(.system(size: 11, weight: .medium, design: .serif))
                            .foregroundColor(Color(hex: "8A7060"))
                            .tracking(3)
                    }

                    Spacer()

                    // Sensor indicator — ornate pill
                    HStack(spacing: 8) {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: vm.isSensorAvailable
                                        ? [Color(hex: "60E060"), Color(hex: "208020")]
                                        : [Color(hex: "E8A838"), Color(hex: "A06010")],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 5
                                )
                            )
                            .frame(width: 8, height: 8)
                            .shadow(color: vm.isSensorAvailable ? .green.opacity(0.5) : .orange.opacity(0.5), radius: 4)
                        Text(vm.isSensorAvailable ? "Hinge Sensor Active" : "Keyboard Mode")
                            .font(.system(size: 11, design: .serif))
                            .foregroundColor(Color(hex: "C0A888"))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color(hex: "1A0E08").opacity(0.6))
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color(hex: "6B4C30").opacity(0.5), lineWidth: 0.5)
                            )
                    )
                }
                .padding(.horizontal, 28)
                .padding(.top, 14)

                // Status row
                HStack(spacing: 14) {
                    OrnateStatusBadge(icon: "music.note", label: "Octave", value: "\(vm.currentOctave)")
                    OrnateStatusBadge(
                        icon: "speaker.wave.2",
                        label: "Drone",
                        value: vm.isDroneOn ? "ON" : "OFF",
                        isActive: vm.isDroneOn
                    )

                    Spacer()

                    if vm.showDebugInfo {
                        VStack(alignment: .trailing, spacing: 1) {
                            Text(String(format: "Angle  %.1f°", vm.currentAngle))
                            Text(String(format: "Vel    %.1f°/s", vm.angularVelocity))
                            Text(String(format: "Press  %.2f", vm.pressure))
                        }
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(Color(hex: "7A6A5A"))
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.black.opacity(0.2))
                        )
                        .transition(.opacity)
                    }
                }
                .padding(.horizontal, 28)
                .padding(.top, 12)
                .animation(.easeInOut(duration: 0.2), value: vm.showDebugInfo)

                // Bellows — the visual centerpiece
                BellowsView(amount: vm.bellowsOpenAmount, pressure: vm.pressure)
                    .frame(height: 70)
                    .padding(.horizontal, 40)
                    .padding(.top, 16)

                Spacer(minLength: 12)

                // Keyboard — inset panel
                VStack(spacing: 0) {
                    // Panel top edge
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "5A3E28"), Color(hex: "3A2418"), Color(hex: "5A3E28")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 4)
                        .cornerRadius(2)

                    KeyboardView(activeNotes: vm.activeNotes, noteMapper: vm.noteMapper)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 8)
                }
                .padding(.horizontal, 20)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: "1E1008"))
                        .shadow(color: .black.opacity(0.5), radius: 8, y: 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [Color(hex: "6B4C30"), Color(hex: "3A2418"), Color(hex: "6B4C30")],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    ),
                                    lineWidth: 1
                                )
                        )
                )
                .padding(.horizontal, 16)

                // Controls hint bar
                HStack(spacing: 20) {
                    KeyHintPill(key: "Z/X", action: "Octave")
                    KeyHintPill(key: "Tab", action: "Drone")
                    KeyHintPill(key: "Space", action: "Bellows")
                    KeyHintPill(key: "`", action: "Debug")
                }
                .padding(.top, 12)
                .padding(.bottom, 10)

                // Bottom ornamental border
                OrnamentalBorder()
                    .frame(height: 3)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
            }
        }
        .focusable()
    }
}

// MARK: - Ornamental Border

struct OrnamentalBorder: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                // Gold line
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "6B4C30").opacity(0.3),
                                Color(hex: "D4A050").opacity(0.6),
                                Color(hex: "F5DEB3").opacity(0.8),
                                Color(hex: "D4A050").opacity(0.6),
                                Color(hex: "6B4C30").opacity(0.3),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1)

                // Center diamond
                Diamond()
                    .fill(Color(hex: "D4A050").opacity(0.6))
                    .frame(width: 8, height: 8)
            }
            .frame(width: w, height: geo.size.height)
        }
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
            p.closeSubpath()
        }
    }
}

// MARK: - Bellows View

struct BellowsView: View {
    let amount: Double
    let pressure: Double

    var body: some View {
        GeometryReader { geo in
            let midY = geo.size.height / 2
            let maxSpread = geo.size.height * 0.4
            let spread = maxSpread * CGFloat(amount)

            ZStack {
                // Glow behind bellows when pressurized
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hex: "E8A838").opacity(pressure * 0.15),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: geo.size.width * 0.3
                        )
                    )
                    .frame(width: geo.size.width * 0.5, height: geo.size.height)

                // Bellows folds
                ForEach(0..<7, id: \.self) { i in
                    let t = CGFloat(i) / 6.0
                    let x = geo.size.width * (0.25 + t * 0.5)
                    let foldSpread = spread * (1.0 - abs(t - 0.5) * 0.6)

                    Path { path in
                        path.move(to: CGPoint(x: x, y: midY - foldSpread))
                        path.addLine(to: CGPoint(x: x, y: midY + foldSpread))
                    }
                    .stroke(
                        Color(hex: "C4956A").opacity(0.4 + amount * 0.4),
                        lineWidth: i == 0 || i == 6 ? 2.5 : 1.5
                    )
                }

                // Top skin
                Path { path in
                    path.move(to: CGPoint(x: geo.size.width * 0.25, y: midY - spread * 0.3))
                    path.addQuadCurve(
                        to: CGPoint(x: geo.size.width * 0.75, y: midY - spread * 0.3),
                        control: CGPoint(x: geo.size.width * 0.5, y: midY - spread)
                    )
                }
                .stroke(Color(hex: "D4A574").opacity(0.6), lineWidth: 1.5)

                // Bottom skin
                Path { path in
                    path.move(to: CGPoint(x: geo.size.width * 0.25, y: midY + spread * 0.3))
                    path.addQuadCurve(
                        to: CGPoint(x: geo.size.width * 0.75, y: midY + spread * 0.3),
                        control: CGPoint(x: geo.size.width * 0.5, y: midY + spread)
                    )
                }
                .stroke(Color(hex: "D4A574").opacity(0.6), lineWidth: 1.5)

                // Pressure bar
                HStack(spacing: 3) {
                    ForEach(0..<12, id: \.self) { i in
                        let threshold = Double(i) / 12.0
                        let isLit = pressure > threshold
                        RoundedRectangle(cornerRadius: 1)
                            .fill(
                                isLit
                                    ? (i < 4 ? Color(hex: "6B8040") : i < 8 ? Color(hex: "D4A050") : Color(hex: "C05030"))
                                    : Color(hex: "3A2A1A")
                            )
                            .frame(width: 6, height: 10)
                            .opacity(isLit ? 0.9 : 0.3)
                    }
                }
                .offset(y: geo.size.height * 0.42)
            }
            .animation(.easeOut(duration: 0.08), value: amount)
        }
    }
}

// MARK: - Keyboard View

struct KeyboardView: View {
    let activeNotes: Set<UInt8>
    let noteMapper: NoteMapper

    private let whiteKeyCodes: [UInt16] = [
        UInt16(kVK_ANSI_A), UInt16(kVK_ANSI_S), UInt16(kVK_ANSI_D),
        UInt16(kVK_ANSI_F), UInt16(kVK_ANSI_G), UInt16(kVK_ANSI_H),
        UInt16(kVK_ANSI_J), UInt16(kVK_ANSI_K), UInt16(kVK_ANSI_L),
        UInt16(kVK_ANSI_Semicolon)
    ]
    private let whiteKeyLabels = ["A", "S", "D", "F", "G", "H", "J", "K", "L", ";"]
    private let whiteNoteNames = ["C", "D", "E", "F", "G", "A", "B", "C", "D", "E"]

    private let blackKeyCodes: [UInt16] = [
        UInt16(kVK_ANSI_W), UInt16(kVK_ANSI_E),
        UInt16(kVK_ANSI_T), UInt16(kVK_ANSI_Y), UInt16(kVK_ANSI_U),
        UInt16(kVK_ANSI_O), UInt16(kVK_ANSI_P)
    ]
    private let blackKeyLabels = ["W", "E", "T", "Y", "U", "O", "P"]
    private let blackNoteNames = ["C#", "D#", "F#", "G#", "A#", "C#", "D#"]
    private let blackKeyPositions: [CGFloat] = [0.5, 1.5, 3.5, 4.5, 5.5, 7.5, 8.5]

    var body: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 3
            let totalSpacing = spacing * CGFloat(whiteKeyCodes.count - 1)
            let whiteKeyWidth = (geo.size.width - totalSpacing) / CGFloat(whiteKeyCodes.count)
            let blackKeyWidth = whiteKeyWidth * 0.62
            let whiteKeyHeight = geo.size.height
            let blackKeyHeight = whiteKeyHeight * 0.58

            ZStack(alignment: .topLeading) {
                // White keys
                HStack(spacing: spacing) {
                    ForEach(0..<whiteKeyCodes.count, id: \.self) { i in
                        let code = whiteKeyCodes[i]
                        let note = noteMapper.midiNote(for: code)
                        let isActive = note != nil && activeNotes.contains(note!)

                        WhiteKey(
                            label: whiteKeyLabels[i],
                            noteName: whiteNoteNames[i],
                            isActive: isActive
                        )
                    }
                }

                // Black keys
                ForEach(0..<blackKeyCodes.count, id: \.self) { i in
                    let code = blackKeyCodes[i]
                    let note = noteMapper.midiNote(for: code)
                    let isActive = note != nil && activeNotes.contains(note!)
                    let xPos = blackKeyPositions[i] * (whiteKeyWidth + spacing) + (whiteKeyWidth - blackKeyWidth) / 2

                    BlackKey(
                        label: blackKeyLabels[i],
                        noteName: blackNoteNames[i],
                        isActive: isActive
                    )
                    .frame(width: blackKeyWidth, height: blackKeyHeight)
                    .offset(x: xPos)
                }
            }
        }
        .frame(height: 170)
    }
}

struct WhiteKey: View {
    let label: String
    let noteName: String
    let isActive: Bool

    var body: some View {
        ZStack {
            // Key body with ivory gradient
            RoundedRectangle(cornerRadius: 5)
                .fill(
                    LinearGradient(
                        colors: isActive
                            ? [Color(hex: "E8C090"), Color(hex: "D4A060")]
                            : [Color(hex: "FFF8EE"), Color(hex: "F0E4D0"), Color(hex: "E8DCC8")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: .black.opacity(isActive ? 0.1 : 0.4), radius: isActive ? 1 : 3, y: isActive ? 1 : 3)

            // Subtle inner highlight
            RoundedRectangle(cornerRadius: 5)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(isActive ? 0.1 : 0.4), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    ),
                    lineWidth: 1
                )

            VStack(spacing: 2) {
                Spacer()
                Text(noteName)
                    .font(.system(size: 12, weight: .semibold, design: .serif))
                    .foregroundColor(isActive ? Color(hex: "4A3020") : Color(hex: "6A5A4A"))
                Text(label)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundColor(Color(hex: "A09080").opacity(0.7))
                    .padding(.bottom, 8)
            }
        }
        .animation(.easeOut(duration: 0.06), value: isActive)
    }
}

struct BlackKey: View {
    let label: String
    let noteName: String
    let isActive: Bool

    var body: some View {
        ZStack {
            // Key body — dark ebony with gloss
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: isActive
                            ? [Color(hex: "8B6914"), Color(hex: "6A4E10")]
                            : [Color(hex: "3A2A1E"), Color(hex: "1E1208"), Color(hex: "0E0804")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: .black.opacity(0.6), radius: isActive ? 1 : 3, y: isActive ? 1 : 3)

            // Gloss highlight
            VStack {
                RoundedRectangle(cornerRadius: 3)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(isActive ? 0.05 : 0.12), Color.clear],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
                    .frame(height: 20)
                    .padding(.horizontal, 2)
                    .padding(.top, 2)
                Spacer()
            }

            VStack {
                Spacer()
                Text(label)
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundColor(Color(hex: "A09080").opacity(0.6))
                    .padding(.bottom, 5)
            }
        }
        .animation(.easeOut(duration: 0.06), value: isActive)
    }
}

// MARK: - Status Badges

struct OrnateStatusBadge: View {
    let icon: String
    let label: String
    let value: String
    var isActive: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundColor(isActive ? Color(hex: "E8A838") : Color(hex: "8A7060"))
            Text(label)
                .font(.system(size: 10, design: .serif))
                .foregroundColor(Color(hex: "8A7060"))
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(isActive ? Color(hex: "E8A838") : Color(hex: "F0DCC0"))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(hex: "1A0E08").opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(
                            isActive
                                ? Color(hex: "E8A838").opacity(0.4)
                                : Color(hex: "5A3E28").opacity(0.5),
                            lineWidth: 0.5
                        )
                )
        )
        .shadow(color: isActive ? Color(hex: "E8A838").opacity(0.15) : .clear, radius: 6)
        .animation(.easeInOut(duration: 0.2), value: isActive)
    }
}

struct KeyHintPill: View {
    let key: String
    let action: String

    var body: some View {
        HStack(spacing: 4) {
            Text(key)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(Color(hex: "D4A050"))
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(hex: "3A2A1A"))
                        .overlay(
                            RoundedRectangle(cornerRadius: 3)
                                .strokeBorder(Color(hex: "5A3E28").opacity(0.6), lineWidth: 0.5)
                        )
                )
            Text(action)
                .font(.system(size: 10, design: .serif))
                .foregroundColor(Color(hex: "6A5A4A"))
        }
    }
}

// MARK: - Hex Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
