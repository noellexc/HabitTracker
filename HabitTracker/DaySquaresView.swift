//
//  DaySquaresView.swift
//  HabitTracker
//
//  Zeigt jeden Challenge-Tag eines Habits als kleines,
//  abgerundetes Quadrat (Heatmap-Stil).
//

import SwiftUI

/// Darstellungszustand eines einzelnen Tages.
enum DayState {
    case done       // erledigt → Habit-Farbe
    case missed     // vergangen, nicht erledigt → neutrale Fläche
    case today      // heute, noch offen → farbiger Rand
    case future     // noch nicht erreicht → nur dünner Rand
}

/// Kleines Quadrat für einen Tag.
struct DaySquare: View {
    let state: DayState
    let color: HabitColor

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 4, style: .continuous)

        switch state {
        case .done:
            shape.fill(color.main)
        case .missed:
            shape.fill(Theme.neutral)
        case .today:
            shape.strokeBorder(color.main, lineWidth: 1.5)
        case .future:
            shape.strokeBorder(Theme.neutralStroke, lineWidth: 1)
        }
    }
}

/// Alle Tage einer Challenge in Zeilen zu je `columns` Quadraten.
struct DaySquaresView: View {
    let habit: Habit
    var columns = 15

    private let calendar = Calendar.current

    /// Zustand für jeden Challenge-Tag – abgeleitet aus Startdatum
    /// und den gespeicherten Einträgen.
    private var states: [DayState] {
        let today = calendar.startOfDay(for: Date())
        let completed = Set(habit.entries.map { calendar.startOfDay(for: $0.date) })

        return (0..<habit.duration).map { offset in
            let day = calendar.date(byAdding: .day, value: offset,
                                    to: calendar.startOfDay(for: habit.startDate)) ?? today
            if completed.contains(day) { return .done }
            if day < today { return .missed }
            if day == today { return .today }
            return .future
        }
    }

    var body: some View {
        let states = states
        let rows = stride(from: 0, to: states.count, by: columns).map {
            Array(states[$0..<min($0 + columns, states.count)])
        }
        let color = HabitColor.forTemplate(habit.templateID)

        VStack(spacing: 4) {
            ForEach(rows.indices, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<columns, id: \.self) { column in
                        Group {
                            if column < rows[row].count {
                                DaySquare(state: rows[row][column], color: color)
                            } else {
                                Color.clear
                            }
                        }
                        .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "\(states.filter { $0 == .done }.count) von \(habit.duration) Tagen erledigt"
        )
    }
}
