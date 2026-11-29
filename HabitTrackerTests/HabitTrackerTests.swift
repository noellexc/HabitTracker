//
//  HabitTrackerTests.swift
//  HabitTrackerTests
//
//  Created by Noelle  on 29.11.26.
//

import Foundation
import Testing
import SwiftData
@testable import HabitTracker

struct HabitTrackerTests {

    @MainActor
    @Test func monthChange() throws {
        let container = try ModelContainer(
            for: Habit.self, HabitEntry.self,
            configurations: ModelConfiguration(
                isStoredInMemoryOnly: true
            )
        )

        let context = container.mainContext
        let calendar = Calendar.current

        let habit = Habit(template: HabitTemplate.all[0])
        habit.startDate = calendar.date(
            from: DateComponents(
                year: 2026, month: 10, day: 30
            )
        )!

        context.insert(habit)

        for offset in 0..<3 {
            let date = calendar.date(
                byAdding: .day,
                value: offset,
                to: habit.startDate
            )!

            context.insert(HabitEntry(date: date, habit: habit))
        }

        let today = calendar.date(
            from: DateComponents(
                year: 2026, month: 11, day: 2
            )
        )!

        let stats = HabitStatistics(habit: habit, today: today)

        #expect(stats.elapsedDays == 4)
        #expect(stats.completedDays == 3)
        #expect(stats.completionRate == 0.75)
        #expect(stats.currentStreak == 3)
        #expect(stats.longestStreak == 3)
        #expect(stats.isFinished == false)
    }

    @MainActor
    @Test func challengeFinished() {
        let habit = Habit(template: HabitTemplate.all[0])

        let today = Calendar.current.date(
            byAdding: .day,
            value: habit.duration,
            to: habit.startDate
        )!

        let stats = HabitStatistics(habit: habit, today: today)

        #expect(stats.isFinished == true)
        #expect(stats.elapsedDays == habit.duration)
    }
}

