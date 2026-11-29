//
//  TodayView.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query private var habits: [Habit]

    private var activeHabits: [Habit] {
        habits.filter { $0.status == .active }
    }

    private var completedHabits: [Habit] {
        habits.filter { $0.status == .completed }
    }

    private var completedToday: Int {
        activeHabits.filter { isDone($0) }.count
    }

    var body: some View {
        Group {
            if activeHabits.isEmpty && completedHabits.isEmpty {
                ContentUnavailableView(
                    "Keine laufenden Habits",
                    systemImage: "checkmark.circle",
                    description: Text(
                        "Wähle unter Entdecken ein Habit aus"
                    )
                )
            } else {
                List {
                    if !activeHabits.isEmpty {
                        Section {
                            Text("\(completedToday) von \(activeHabits.count) heute erledigt")
                                .font(.headline)

                            ProgressView(
                                value: Double(completedToday),
                                total: Double(activeHabits.count)
                            )
                        }

                        Section("Meine Habits") {
                            ForEach(activeHabits) { habit in
                                habitRow(habit)
                            }
                        }
                    }

                    if !completedHabits.isEmpty {
                        Section("Abgeschlossen") {
                            ForEach(completedHabits) { habit in
                                let stats = HabitStatistics(habit: habit)

                                NavigationLink {
                                    HabitDetailView(habit: habit)
                                } label: {
                                    HStack {
                                        Image(systemName: habit.symbol)

                                        VStack(alignment: .leading) {
                                            Text(habit.title)

                                            Text("\(stats.completedDays) von \(habit.duration) Tagen")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Heute")
        .onAppear {
            updateStatus()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                updateStatus()
            }
        }
    }

    private func habitRow(_ habit: Habit) -> some View {
        let stats = HabitStatistics(habit: habit)

        return HStack(spacing: 16) {
            Image(systemName: habit.symbol)
                .font(.title2)
                .frame(width: 40)

            NavigationLink {
                HabitDetailView(habit: habit)
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(habit.title)
                        .font(.headline)

                    Text("Tag \(stats.elapsedDays) von \(habit.duration)")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    ProgressView(value: stats.progress)
                }
            }

            Button {
                toggleToday(habit)
            } label: {
                Image(systemName: isDone(habit)
                      ? "checkmark.circle.fill"
                      : "circle")
                    .font(.title2)
            }
            .buttonStyle(.borderless)
        }
    }

    private func isDone(_ habit: Habit) -> Bool {
        habit.entries.contains {
            Calendar.current.isDateInToday($0.date)
        }
    }

    private func toggleToday(_ habit: Habit) {
        updateStatus()
        guard habit.status == .active else { return }

        if let entry = habit.entries.first(where: {
            Calendar.current.isDateInToday($0.date)
        }) {
            modelContext.delete(entry)
        } else {
            let entry = HabitEntry(date: Date(), habit: habit)
            modelContext.insert(entry)
        }
    }

    private func updateStatus() {
        for habit in activeHabits {
            if HabitStatistics(habit: habit).isFinished {
                NotificationManager.removeReminder(for: habit)
                habit.reminderTime = nil
                habit.status = .completed
            }
        }
    }
}
