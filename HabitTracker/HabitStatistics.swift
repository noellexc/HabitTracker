//
//  HabitStatistics.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import Foundation

struct HabitStatistics {
    let habit: Habit
    var today: Date = Date()

    private let calendar = Calendar.current

    var elapsedDays: Int {
        let start = calendar.startOfDay(for: habit.startDate)
        let end = calendar.startOfDay(for: today)

        let days = calendar.dateComponents(
            [.day], from: start, to: end
        ).day ?? 0

        return max(0, min(days + 1, habit.duration))
    }

    var completedDays: Int {
        completedDates.count
    }

    var completionRate: Double {
        guard elapsedDays > 0 else { return 0 }
        return Double(completedDays) / Double(elapsedDays)
    }

    var progress: Double {
        Double(completedDays) / Double(habit.duration)
    }

    private var completedDates: Set<Date> {
        Set(habit.entries.map {
            calendar.startOfDay(for: $0.date)
        }.filter {
            $0 >= habit.startDate &&
            $0 <= calendar.startOfDay(for: today) &&
            $0 < endDate
        })
    }

    var endDate: Date {
        calendar.date(
            byAdding: .day,
            value: habit.duration,
            to: habit.startDate
        ) ?? habit.startDate
    }

    var isFinished: Bool {
        calendar.startOfDay(for: today) >= endDate
    }

    var currentStreak: Int {
        guard elapsedDays > 0 else { return 0 }

        var date = min(
            calendar.startOfDay(for: today),
            calendar.date(byAdding: .day, value: -1,
                          to: endDate) ?? today
        )

        if calendar.isDate(date, inSameDayAs: today),
           !completedDates.contains(date) {
            date = calendar.date(
                byAdding: .day, value: -1, to: date
            ) ?? date
        }

        var count = 0

        while completedDates.contains(date) {
            count += 1
            date = calendar.date(
                byAdding: .day, value: -1, to: date
            ) ?? date
        }

        return count
    }

    var longestStreak: Int {
        var longest = 0
        var current = 0
        var previousDate: Date?

        for date in completedDates.sorted() {
            if let previousDate,
               calendar.dateComponents(
                   [.day], from: previousDate, to: date
               ).day == 1 {
                current += 1
            } else {
                current = 1
            }

            longest = max(longest, current)
            previousDate = date
        }

        return longest
    }
}
