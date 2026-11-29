//
//  DiscoverView.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import SwiftUI

struct DiscoverView: View {
    var body: some View {
        List(HabitTemplate.all) { template in
            NavigationLink {
                HabitPreviewView(template: template)
            } label: {
                HStack(spacing: 16) {
                    Image(systemName: template.symbol)
                        .font(.title2)
                        .frame(width: 40)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(template.title)
                            .font(.headline)

                        Text(template.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Text("\(template.duration) Tage")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Entdecken")
    }
}
