import Carbon.HIToolbox

/// Maps keyboard key codes to MIDI note numbers for harmonium layout.
///
/// White keys: A S D F G H J K L ; → C D E F G A B C D E
/// Black keys: W E T Y U O P → C# D# F# G# A# C# D#
struct NoteMapper {
    /// Base octave (middle C = octave 4, MIDI note 60)
    var baseOctave: Int = 4

    /// White key mappings: keyCode → semitone offset from C
    private let whiteKeys: [UInt16: Int] = [
        UInt16(kVK_ANSI_A): 0,   // C
        UInt16(kVK_ANSI_S): 2,   // D
        UInt16(kVK_ANSI_D): 4,   // E
        UInt16(kVK_ANSI_F): 5,   // F
        UInt16(kVK_ANSI_G): 7,   // G
        UInt16(kVK_ANSI_H): 9,   // A
        UInt16(kVK_ANSI_J): 11,  // B
        UInt16(kVK_ANSI_K): 12,  // C (next octave)
        UInt16(kVK_ANSI_L): 14,  // D (next octave)
        UInt16(kVK_ANSI_Semicolon): 16  // E (next octave)
    ]

    /// Black key mappings: keyCode → semitone offset from C
    private let blackKeys: [UInt16: Int] = [
        UInt16(kVK_ANSI_W): 1,   // C#
        UInt16(kVK_ANSI_E): 3,   // D#
        UInt16(kVK_ANSI_T): 6,   // F#
        UInt16(kVK_ANSI_Y): 8,   // G#
        UInt16(kVK_ANSI_U): 10,  // A#
        UInt16(kVK_ANSI_O): 13,  // C# (next octave)
        UInt16(kVK_ANSI_P): 15   // D# (next octave)
    ]

    /// Returns the MIDI note number for a given key code, or nil if not a note key.
    func midiNote(for keyCode: UInt16) -> UInt8? {
        let semitone: Int?
        if let s = whiteKeys[keyCode] {
            semitone = s
        } else if let s = blackKeys[keyCode] {
            semitone = s
        } else {
            return nil
        }

        let note = (baseOctave + 1) * 12 + semitone!  // MIDI: C4 = 60
        guard note >= 0 && note <= 127 else { return nil }
        return UInt8(note)
    }

    /// Returns true if this keyCode is a note key (white or black)
    func isNoteKey(_ keyCode: UInt16) -> Bool {
        whiteKeys[keyCode] != nil || blackKeys[keyCode] != nil
    }

    /// Returns true if this keyCode maps to a black key
    func isBlackKey(_ keyCode: UInt16) -> Bool {
        blackKeys[keyCode] != nil
    }

    /// All note key codes
    var allNoteKeyCodes: Set<UInt16> {
        Set(whiteKeys.keys).union(Set(blackKeys.keys))
    }
}
