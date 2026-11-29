//
//  HabitDetailView.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import SwiftUI
import SwiftData

struct HabitDetailView: View {
    let habit: Habit

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var displayedMonth = Date()
    @State private var showEndConfirmation = false
    @State private var reminderEnabled = false
    @State private var reminderTime = Date()
    @State private var showReminderError = false

    private let calendar = Calendar.current

    private var stats: HabitStatistics {
        HabitStatistics(habit: habit)
    }

    var body: some View {
        List {
            Section {
                Text(habit.title)
                    .font(.title2.bold())

                Text("Tag \(stats.elapsedDays) von \(habit.duration)")

                ProgressView(value: stats.progress)
            }

            Section("Auswertung") {
                LabeledContent("Quote") {
                    Text(stats.completionRate, format: .percent.precision(.fractionLength(0)))
                }

                LabeledContent("Aktueller Streak",
                               value: "\(stats.currentStreak) Tage")

                LabeledContent("Längster Streak",
                               value: "\(stats.longestStreak) Tage")
            }

            Section("Kalender") {
                HStack {
                    Button {
                        changeMonth(-1)
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .buttonStyle(.borderless)

                    Spacer()

                    Text(displayedMonth.formatted(.dateTime.month(.wide).year()))
                        .font(.headline)

                    Spacer()

                    Button {
                        changeMonth(1)
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .buttonStyle(.borderless)
                }

                Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                    GridRow {
                        ForEach(["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"],
                                id: \.self) { day in
                            Text(day)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    ForEach(0..<6, id: \.self) { week in
                        GridRow {
                            ForEach(0..<7, id: \.self) { weekday in
                                let index = week * 7 + weekday - leadingSpaces

                                if daysInMonth.indices.contains(index) {
                                    dayCell(daysInMonth[index])
                                } else {
                                    Color.clear
                                        .frame(width: 32, height: 32)
                                }
                            }
                        }
                    }
                }
            }
            if habit.status == .active {
                Section("Erinnerung") {
                    Toggle("Tägliche Erinnerung",
                           isOn: $reminderEnabled)
                        .onChange(of: reminderEnabled) { _, enabled in
                            if !enabled {
                                NotificationManager.removeReminder(for: habit)
                                habit.reminderTime = nil
                            }
                        }

                    if reminderEnabled {
                        DatePicker(
                            "Uhrzeit",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )

                        Button("Erinnerung speichern") {
                            Task {
                                await saveReminder()
                            }
                        }
                    }
                }
            }
            if habit.status == .active {
                Section {
                    Button("Habit beenden", role: .destructive) {
                        showEndConfirmation = true
                    }
                }
            }
        }
        .navigationTitle("Details")
        .onAppear {
            reminderEnabled = habit.reminderTime != nil
            reminderTime = habit.reminderTime ?? Date()
        }
        .alert("Erinnerung nicht verfügbar",
               isPresented: $showReminderError) {
            Button("OK", role: .cancel) {}
        }
               .alert(
                   "Habit wirklich beenden?",
                   isPresented: $showEndConfirmation
               )
        {
            Button("Habit beenden", role: .destructive) {
                NotificationManager.removeReminder(for: habit)
                habit.reminderTime = nil
                habit.status = .ended
                dismiss()
            }

            Button("Abbrechen", role: .cancel) {}
        }
    }

    private var monthStart: Date {
        calendar.dateInterval(
            of: .month, for: displayedMonth
        )?.start ?? displayedMonth
    }

    private var leadingSpaces: Int {
        let weekday = calendar.component(
            .weekday, from: monthStart
        )
        return (weekday + 5) % 7
    }

    private var daysInMonth: [Date] {
        guard let range = calendar.range(
            of: .day, in: .month, for: displayedMonth
        ) else { return [] }

        return range.compactMap { day in
            calendar.date(
                byAdding: .day,
                value: day - 1,
                to: monthStart
            )
        }
    }

    private func changeMonth(_ amount: Int) {
        displayedMonth = calendar.date(
            byAdding: .month,
            value: amount,
            to: displayedMonth
        ) ?? displayedMonth
    }

    private func isCompleted(_ date: Date) -> Bool {
        habit.entries.contains {
            calendar.isDate($0.date, inSameDayAs: date)
        }
    }

    private func isEditable(_ date: Date) -> Bool {
        habit.status == .active &&
        date >= habit.startDate &&
        date <= calendar.startOfDay(for: Date()) &&
        date < stats.endDate
    }

    private func dayCell(_ date: Date) -> some View {
        let completed = isCompleted(date)
        let editable = isEditable(date)

        return Button {
            toggleDay(date)
        } label: {
            Text("\(calendar.component(.day, from: date))")
                .font(.caption)
                .frame(width: 32, height: 32)
                .background(
                    completed ? Color.green :
                    editable ? Color.gray.opacity(0.2) :
                    Color.clear
                )
                .foregroundStyle(
                    completed ? Color.white :
                    editable ? Color.primary :
                    Color.secondary
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .disabled(!editable)
    }

    private func toggleDay(_ date: Date) {
        guard isEditable(date) else { return }

        if let entry = habit.entries.first(where: {
            calendar.isDate($0.date, inSameDayAs: date)
        }) {
            modelContext.delete(entry)
        } else {
            let entry = HabitEntry(date: date, habit: habit)
            modelContext.insert(entry)
        }
    }
    @MainActor
    private func saveReminder() async {
        if reminderEnabled {
            let granted = await NotificationManager
                .requestPermission()

            guard granted else {
                reminderEnabled = habit.reminderTime != nil
                showReminderError = true
                return
            }

            let previousTime = habit.reminderTime
            habit.reminderTime = reminderTime

            do {
                try await NotificationManager
                    .scheduleReminder(for: habit)
            } catch {
                habit.reminderTime = previousTime
                reminderEnabled = previousTime != nil
                showReminderError = true
            }
        } else {
            NotificationManager.removeReminder(for: habit)
            habit.reminderTime = nil
        }
    }
}
