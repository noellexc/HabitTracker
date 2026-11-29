//
//  Theme.swift
//  HabitTracker
//
//  Zentrale Farben, Habit-Farben und wiederverwendbare
//  Gestaltungsbausteine der Benutzeroberfläche.
//

import SwiftUI
import UIKit

// MARK: - Farben

extension Color {
    /// Erzeugt eine Farbe aus einem Hex-Wert, z. B. 0xA3B99D.
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    /// Farbe mit getrennten Werten für hellen und dunklen Modus.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }
}

enum Theme {
    /// Warmer Creme-Hintergrund aller Bildschirme.
    static let background = Color(light: 0xF7F3EC, dark: 0x1C1B19)

    /// Fläche der abgerundeten Karten.
    static let card = Color(light: 0xFFFFFF, dark: 0x2C2A26)

    /// Salbeigrün als übergreifende Akzentfarbe
    /// (im hellen Modus abgedunkelt für ausreichenden Kontrast).
    static let sage = Color(light: 0x5B7354, dark: 0xA3B99D)

    /// Text auf gefüllten Akzent- bzw. Habit-Flächen.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1C1B19)

    /// Neutrale Fläche für offene, bereits vergangene Tage.
    static let neutral = Color.primary.opacity(0.10)

    /// Rand für zukünftige Tage.
    static let neutralStroke = Color.primary.opacity(0.14)

    static let cornerRadius: CGFloat = 20
}

// MARK: - Habit-Farben

/// Jedes Habit besitzt zwei Töne:
/// `soft` (Pastell) für Flächen und `main` für erledigte Tage,
/// Symbole und den Abhaken-Button (Kontrast mind. 4,5 : 1).
struct HabitColor {
    let soft: Color
    let main: Color

    static func forTemplate(_ templateID: String) -> HabitColor {
        switch templateID {
        case "yoga":       return HabitColor(pastel: 0xA3B99D, strong: 0x627E5A)
        case "reading":    return HabitColor(pastel: 0xA1B8D3, strong: 0x5079AA)
        case "sport":      return HabitColor(pastel: 0xDEB68D, strong: 0xA2692F)
        case "water":      return HabitColor(pastel: 0x9ECBCD, strong: 0x437F82)
        case "walking":    return HabitColor(pastel: 0xC2CC9D, strong: 0x6F7C41)
        case "meditation": return HabitColor(pastel: 0xC3AFD5, strong: 0x8C65AE)
        default:           return HabitColor(pastel: 0xA3B99D, strong: 0x5B7354)
        }
    }

    private init(pastel: UInt32, strong: UInt32) {
        // Heller Modus: Pastell als Fläche, kräftiger Ton für Inhalte.
        // Dunkler Modus: Pastell leuchtet ausreichend auf dunklem Grund.
        soft = Color(light: pastel, dark: strong).opacity(0.35)
        main = Color(light: strong, dark: pastel)
    }
}

// MARK: - Bausteine

extension View {
    /// Abgerundete Karte mit Innenabstand – ohne Schatten.
    func card(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Theme.card,
                in: RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
            )
    }
}

/// Abgerundete Farbfläche mit SF Symbol.
struct SymbolTile: View {
    let symbol: String
    let color: HabitColor
    var size: CGFloat = 44

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.45, weight: .medium))
            .foregroundStyle(color.main)
            .frame(width: size, height: size)
            .background(
                color.soft,
                in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
            )
            .accessibilityHidden(true)
    }
}

/// Korrekte Einzahl/Mehrzahl, z. B. „1 Tag“, „3 Tage“.
func dayCount(_ count: Int) -> String {
    count == 1 ? "1 Tag" : "\(count) Tage"
}
