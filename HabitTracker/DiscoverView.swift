//
//  DiscoverView.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import SwiftUI

struct DiscoverView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(HabitTemplate.all) { template in
                    NavigationLink {
                        HabitPreviewView(template: template)
                    } label: {
                        templateCard(template)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Theme.background)
        .navigationTitle("Entdecken")
    }

    private func templateCard(_ template: HabitTemplate) -> some View {
        HStack(spacing: 14) {
            SymbolTile(
                symbol: template.symbol,
                color: HabitColor.forTemplate(template.id),
                size: 52
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(template.title)
                    .font(.headline)

                Text(template.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(dayCount(template.duration))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Theme.neutral, in: Capsule())
                    .padding(.top, 2)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .card()
        .contentShape(Rectangle())
    }
}
