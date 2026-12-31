import SwiftUI

enum Theme {
    /// Text
    static let espresso = Color(red: 43 / 255, green: 27 / 255, blue: 20 / 255)
    /// Background
    static let oatCream = Color(red: 246 / 255, green: 237 / 255, blue: 223 / 255)
    /// Buttons, with espresso text
    static let tangerine = Color(red: 232 / 255, green: 105 / 255, blue: 44 / 255)
    /// Tags and loot. Use only with large or white text.
    static let matcha = Color(red: 95 / 255, green: 122 / 255, blue: 90 / 255)

    /// Feed journal surfaces and ink, from the Goblin Den design.
    static let feedShell = Color(red: 245 / 255, green: 242 / 255, blue: 229 / 255)
    static let feedPaper = Color(red: 255 / 255, green: 252 / 255, blue: 242 / 255)
    static let feedInk = Color(red: 38 / 255, green: 40 / 255, blue: 25 / 255)
    static let feedDen = Color(red: 34 / 255, green: 47 / 255, blue: 32 / 255)
    static let feedMoss = Color(red: 57 / 255, green: 82 / 255, blue: 55 / 255)
    static let feedGoblin = Color(red: 211 / 255, green: 233 / 255, blue: 126 / 255)
    static let feedLichen = Color(red: 230 / 255, green: 236 / 255, blue: 205 / 255)
    static let feedMuted = Color(red: 85 / 255, green: 84 / 255, blue: 67 / 255)
    static let feedRust = Color(red: 145 / 255, green: 66 / 255, blue: 36 / 255)
    static let feedSand = Color(red: 239 / 255, green: 234 / 255, blue: 216 / 255)
    static let feedRitualBody = Color(red: 238 / 255, green: 237 / 255, blue: 218 / 255)
    /// Card and control edges. Darker than the design line so contrast stays at least 3:1.
    static let feedLineStrong = Color(red: 138 / 255, green: 132 / 255, blue: 112 / 255)
    /// Empty beans on paper. Do not use this brown for small text on the shell.
    static let feedEmptyBean = Color(red: 130 / 255, green: 107 / 255, blue: 89 / 255)
    /// Small text on the shell if a café name sits off a card. Darker than the design café brown.
    static let feedCafeOnShell = Color(red: 107 / 255, green: 87 / 255, blue: 72 / 255)
    static let feedCupTan = Color(red: 239 / 255, green: 225 / 255, blue: 196 / 255)
    static let feedCupTanInk = Color(red: 103 / 255, green: 74 / 255, blue: 34 / 255)
    static let feedCupPeach = Color(red: 243 / 255, green: 223 / 255, blue: 210 / 255)
    static let feedCoverBrown = Color(red: 110 / 255, green: 65 / 255, blue: 46 / 255)
    static let feedCoverBrownDeep = Color(red: 67 / 255, green: 39 / 255, blue: 29 / 255)
    static let feedOrnament = Color(red: 85 / 255, green: 105 / 255, blue: 74 / 255)
}
