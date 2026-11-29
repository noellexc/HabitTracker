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
    // Feste Reihenfolge (älteste Challenge zuerst), damit die Karten
    // beim Abhaken oder Zurücknavigieren nicht ihre Position wechseln.
    @Query(sort: [SortDescriptor(\Habit.startDate), SortDescriptor(\Habit.title)])
    private var habits: [Habit]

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
                emptyState
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        if !activeHabits.isEmpty {
                            progressCard

                            section("Meine Habits") {
                                ForEach(activeHabits) { habit in
                                    habitCard(habit)
                                }
                            }
                        }

                        if !completedHabits.isEmpty {
                            section("Abgeschlossen") {
                                ForEach(completedHabits) { habit in
                                    completedCard(habit)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Theme.background)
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

    // MARK: - Tagesfortschritt

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Date(), format: .dateTime.weekday(.wide).day().month(.wide))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("\(completedToday) von \(activeHabits.count) erledigt")
                .font(.title2.bold())

            // Ein Segment pro laufendem Habit, gefüllt in der Habit-Farbe,
            // sobald es heute abgehakt wurde.
            HStack(spacing: 6) {
                ForEach(activeHabits) { habit in
                    let color = HabitColor.forTemplate(habit.templateID)
                    Capsule()
                        .fill(isDone(habit) ? color.main : Theme.neutral)
                        .frame(height: 8)
                }
            }
            .accessibilityHidden(true)
        }
        .card(padding: 20)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Laufende Habits

    private func habitCard(_ habit: Habit) -> some View {
        let stats = HabitStatistics(habit: habit)
        let color = HabitColor.forTemplate(habit.templateID)
        let done = isDone(habit)

        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                NavigationLink {
                    HabitDetailView(habit: habit)
                } label: {
                    HStack(spacing: 12) {
                        SymbolTile(symbol: habit.symbol, color: color)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(habit.title)
                                .font(.headline)
                                .foregroundStyle(.primary)

                            Text("Tag \(stats.elapsedDays) von \(habit.duration)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Button {
                    toggleToday(habit)
                } label: {
                    Image(systemName: done ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 30, weight: .regular))
                        .foregroundStyle(done ? color.main : Color.secondary)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(done ? "Heute erledigt" : "Heute abhaken")
                .accessibilityValue(habit.title)
            }

            NavigationLink {
                HabitDetailView(habit: habit)
            } label: {
                DaySquaresView(habit: habit)
            }
            .buttonStyle(.plain)
        }
        .card()
    }

    // MARK: - Abgeschlossene Habits

    private func completedCard(_ habit: Habit) -> some View {
        let stats = HabitStatistics(habit: habit)
        let color = HabitColor.forTemplate(habit.templateID)

        return NavigationLink {
            HabitDetailView(habit: habit)
        } label: {
            HStack(spacing: 12) {
                SymbolTile(symbol: habit.symbol, color: color, size: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.title)
                        .font(.headline)

                    Text("\(stats.completedDays) von \(habit.duration) Tagen")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .card()
        }
        .buttonStyle(.plain)
    }

    // MARK: - Leerer Zustand

    private var emptyState: some View {
        VStack(spacing: 16) {
            // Dekorative Mini-Heatmap in der Akzentfarbe
            Grid(horizontalSpacing: 6, verticalSpacing: 6) {
                ForEach(0..<3, id: \.self) { row in
                    GridRow {
                        ForEach(0..<5, id: \.self) { column in
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(Theme.sage.opacity((row + column) % 3 == 0 ? 0.8 : 0.2))
                                .frame(width: 22, height: 22)
                        }
                    }
                }
            }
            .accessibilityHidden(true)

            Text("Keine laufenden Habits")
                .font(.title3.bold())

            Text("Wähle unter Entdecken ein Habit aus")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Hilfsfunktionen

    private func section<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3.bold())
                .accessibilityAddTraits(.isHeader)

            content()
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
