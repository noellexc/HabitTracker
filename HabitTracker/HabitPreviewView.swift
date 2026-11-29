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

    private var color: HabitColor {
        HabitColor.forTemplate(template.id)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                headerCard
                reminderCard
                addSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Theme.background)
        .navigationTitle("Habit")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Erinnerung nicht verfügbar",
               isPresented: $showReminderError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Das Habit wurde ohne Erinnerung hinzugefügt")
        }
    }

    // MARK: - Kopfbereich

    private var headerCard: some View {
        VStack(spacing: 12) {
            SymbolTile(symbol: template.symbol, color: color, size: 96)
                .padding(.bottom, 4)

            Text(template.title)
                .font(.title.bold())

            Text(template.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Label(dayCount(template.duration), systemImage: "calendar")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(color.main)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(color.soft, in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .card(padding: 24)
    }

    // MARK: - Erinnerung

    private var reminderCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $reminderEnabled) {
                Label("Tägliche Erinnerung", systemImage: "bell")
            }
            .tint(Theme.sage)

            if reminderEnabled {
                Divider()

                DatePicker(
                    "Uhrzeit",
                    selection: $reminderTime,
                    displayedComponents: .hourAndMinute
                )
            }
        }
        .card()
    }

    // MARK: - Hinzufügen

    private var addSection: some View {
        VStack(spacing: 8) {
            Button {
                Task {
                    await addHabit()
                }
            } label: {
                Text("Hinzufügen")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 52)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.roundedRectangle(radius: 16))
            .tint(Theme.sage)
            // Deaktiviert: gedämpfter Text, damit er auf Grau lesbar bleibt.
            .foregroundStyle(alreadyActive ? Color.secondary : Theme.onAccent)
            .disabled(alreadyActive)

            if alreadyActive {
                Text("Dieses Habit läuft bereits")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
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
