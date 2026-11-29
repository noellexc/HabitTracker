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

    private var color: HabitColor {
        HabitColor.forTemplate(habit.templateID)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                headerCard
                metricsSection
                calendarCard

                if habit.status == .active {
                    reminderCard
                    endButton
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Theme.background)
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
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
        ) {
            Button("Habit beenden", role: .destructive) {
                NotificationManager.removeReminder(for: habit)
                habit.reminderTime = nil
                habit.status = .ended
                dismiss()
            }

            Button("Abbrechen", role: .cancel) {}
        }
    }

    // MARK: - Kopfbereich

    private var headerCard: some View {
        HStack(spacing: 14) {
            SymbolTile(symbol: habit.symbol, color: color, size: 56)

            VStack(alignment: .leading, spacing: 2) {
                Text(habit.title)
                    .font(.title2.bold())

                Text("Tag \(stats.elapsedDays) von \(habit.duration)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .card()
    }

    // MARK: - Kennzahlen

    private var metricsSection: some View {
        // Bei sehr großer Schrift werden die Karten untereinander angeordnet.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { metricCards }
            VStack(spacing: 12) { metricCards }
        }
    }

    @ViewBuilder
    private var metricCards: some View {
        metricCard(
            title: "Quote",
            value: Text(stats.completionRate, format: .percent.precision(.fractionLength(0)))
        )
        metricCard(title: "Aktueller Streak", value: Text(dayCount(stats.currentStreak)))
        metricCard(title: "Längster Streak", value: Text(dayCount(stats.longestStreak)))
    }

    private func metricCard(title: String, value: Text) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            value
                .font(.title3.bold())
                .foregroundStyle(color.main)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .card(padding: 14)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Kalender

    private var calendarCard: some View {
        VStack(spacing: 16) {
            HStack {
                Button {
                    changeMonth(-1)
                } label: {
                    Image(systemName: "chevron.left")
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Vorheriger Monat")

                Spacer()

                Text(displayedMonth, format: .dateTime.month(.wide).year())
                    .font(.headline)

                Spacer()

                Button {
                    changeMonth(1)
                } label: {
                    Image(systemName: "chevron.right")
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Nächster Monat")
            }
            .tint(Theme.sage)

            // Grid/GridRow statt LazyVGrid (vermeidet frühere Layoutfehler)
            Grid(horizontalSpacing: 6, verticalSpacing: 6) {
                GridRow {
                    ForEach(["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"],
                            id: \.self) { day in
                        Text(day)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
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
                                    .frame(maxWidth: .infinity, minHeight: 36)
                            }
                        }
                    }
                }
            }

            legend
        }
        .card()
    }

    private var legend: some View {
        // Bei großer Schrift zweispaltig statt in einer Zeile.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                doneLegend
                openLegend
                todayLegend
                plannedLegend
            }
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 6) {
                GridRow {
                    doneLegend
                    openLegend
                }
                GridRow {
                    todayLegend
                    plannedLegend
                }
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var doneLegend: some View {
        legendItem("Erledigt") {
            RoundedRectangle(cornerRadius: 3).fill(color.main)
        }
    }

    private var openLegend: some View {
        legendItem("Offen") {
            RoundedRectangle(cornerRadius: 3).fill(Theme.neutral)
        }
    }

    private var todayLegend: some View {
        legendItem("Heute") {
            RoundedRectangle(cornerRadius: 3).strokeBorder(color.main, lineWidth: 1.5)
        }
    }

    private var plannedLegend: some View {
        legendItem("Geplant") {
            RoundedRectangle(cornerRadius: 3).strokeBorder(Theme.neutralStroke, lineWidth: 1)
        }
    }

    private func legendItem<S: View>(_ title: String, @ViewBuilder swatch: () -> S) -> some View {
        HStack(spacing: 6) {
            swatch().frame(width: 12, height: 12)
            Text(title)
        }
    }

    // MARK: - Erinnerung

    private var reminderCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $reminderEnabled) {
                Label("Tägliche Erinnerung", systemImage: "bell")
            }
            .tint(Theme.sage)
            .onChange(of: reminderEnabled) { _, enabled in
                if !enabled {
                    NotificationManager.removeReminder(for: habit)
                    habit.reminderTime = nil
                }
            }

            if reminderEnabled {
                Divider()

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
                .buttonStyle(.bordered)
                .tint(Theme.sage)
            }
        }
        .card()
    }

    // MARK: - Beenden

    private var endButton: some View {
        Button(role: .destructive) {
            showEndConfirmation = true
        } label: {
            Text("Habit beenden")
                .font(.body.weight(.medium))
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .card(padding: 8)
    }

    // MARK: - Kalenderlogik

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
        let isToday = calendar.isDateInToday(date)
        let isPlanned = habit.status == .active &&
            date > calendar.startOfDay(for: Date()) &&
            date < stats.endDate
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)

        return Button {
            toggleDay(date)
        } label: {
            Text("\(calendar.component(.day, from: date))")
                .font(.footnote.weight(completed ? .semibold : .regular))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, minHeight: 36)
                .background(
                    completed ? color.main :
                    editable && !isToday ? Theme.neutral :
                    Color.clear,
                    in: shape
                )
                .overlay {
                    if isToday && !completed {
                        shape.strokeBorder(color.main, lineWidth: 1.5)
                    } else if isPlanned {
                        shape.strokeBorder(Theme.neutralStroke, lineWidth: 1)
                    }
                }
                .foregroundStyle(
                    completed ? Theme.onAccent :
                    editable ? Color.primary :
                    Color.secondary
                )
        }
        .buttonStyle(.plain)
        .disabled(!editable)
        .accessibilityLabel(
            date.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "de_DE")))
        )
        .accessibilityValue(completed ? "Erledigt" : "Nicht erledigt")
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
