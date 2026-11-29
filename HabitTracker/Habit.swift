//
//  Habit.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import Foundation
import SwiftData

enum HabitStatus: String, Codable {
    case active
    case completed
    case ended
}

@Model
final class Habit {
    var id: UUID
    var templateID: String
    var title: String
    var symbol: String
    var color: String
    var duration: Int
    var startDate: Date
    var reminderTime: Date?
    var status: HabitStatus

    @Relationship(deleteRule: .cascade, inverse: \HabitEntry.habit)
    var entries: [HabitEntry] = []

    init(template: HabitTemplate, reminderTime: Date? = nil) {
        self.id = UUID()
        self.templateID = template.id
        self.title = template.title
        self.symbol = template.symbol
        self.color = template.color
        self.duration = template.duration
        self.startDate = Calendar.current.startOfDay(for: Date())
        self.reminderTime = reminderTime
        self.status = .active
    }
}

@Model
final class HabitEntry {
    var date: Date
    var habit: Habit?

    init(date: Date, habit: Habit) {
        self.date = Calendar.current.startOfDay(for: date)
        self.habit = habit
    }
}
