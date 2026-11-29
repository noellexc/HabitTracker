//
//  NotificationManager.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import Foundation
import UserNotifications

struct NotificationManager {

    static func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func scheduleReminder(for habit: Habit) async throws {
        guard let reminderTime = habit.reminderTime else {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Habit Tracker"
        content.body = "Zeit für dein Habit: \(habit.title)"
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.hour, .minute],
            from: reminderTime
        )

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: habit.id.uuidString,
            content: content,
            trigger: trigger
        )

        try await UNUserNotificationCenter.current().add(request)
    }

    static func removeReminder(for habit: Habit) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: [habit.id.uuidString]
            )
    }
}

