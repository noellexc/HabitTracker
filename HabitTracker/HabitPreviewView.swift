//
//  HabitPreviewView.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import SwiftUI
import SwiftData

struct HabitPreviewView: View {
    let template: HabitTemplate

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var habits: [Habit]

    @State private var reminderEnabled = false
    @State private var reminderTime = Date()
    @State private var showReminderError = false

    private var alreadyActive: Bool {
        habits.contains {
            $0.templateID == template.id &&
            $0.status == .active
        }
    }

    var body: some View {
        Form {
            Section {
                Image(systemName: template.symbol)
                    .font(.system(size: 48))

                Text(template.title)
                    .font(.title2)

                Text(template.description)

                Text("\(template.duration) Tage")
            }

            Section("Erinnerung") {
                Toggle("Tägliche Erinnerung",
                       isOn: $reminderEnabled)

                if reminderEnabled {
                    DatePicker(
                        "Uhrzeit",
                        selection: $reminderTime,
                        displayedComponents: .hourAndMinute
                    )
                }
            }

            Section {
                Button("Hinzufügen") {
                    Task {
                        await addHabit()
                    }
                }
                .disabled(alreadyActive)

                if alreadyActive {
                    Text("Dieses Habit läuft bereits")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Habit")
        .alert("Erinnerung nicht verfügbar",
               isPresented: $showReminderError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Das Habit wurde ohne Erinnerung hinzugefügt")
        }
    }

    @MainActor
    private func addHabit() async {
        guard !alreadyActive else { return }

        let habit = Habit(template: template)
        modelContext.insert(habit)

        if reminderEnabled {
            let granted = await NotificationManager
                .requestPermission()

            if granted {
                habit.reminderTime = reminderTime

                do {
                    try await NotificationManager
                        .scheduleReminder(for: habit)
                } catch {
                    habit.reminderTime = nil
                    showReminderError = true
                    return
                }
            } else {
                showReminderError = true
                return
            }
        }

        dismiss()
    }
}

