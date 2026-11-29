//
//  HabitTemplate.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import SwiftUI

struct HabitTemplate: Identifiable {
    let id: String
    let title: String
    let description: String
    let symbol: String
    let color: String
    let duration: Int

    static let all: [HabitTemplate] = [
        .init(id: "yoga", title: "Yoga",
              description: "15 Minuten Yoga täglich",
              symbol: "figure.yoga",
              color: "purple", duration: 30),

        .init(id: "reading", title: "Lesen",
              description: "10 Seiten täglich lesen",
              symbol: "book",
              color: "blue", duration: 21),

        .init(id: "sport", title: "Sport",
              description: "30 Minuten Sport täglich",
              symbol: "figure.run",
              color: "orange", duration: 30),

        .init(id: "water", title: "Wasser trinken",
              description: "2 Liter Wasser täglich trinken",
              symbol: "drop",
              color: "cyan", duration: 30),

        .init(id: "walking", title: "Spaziergang",
              description: "20 Minuten täglich spazieren",
              symbol: "figure.walk",
              color: "green", duration: 30),

        .init(id: "meditation", title: "Meditation",
              description: "5 Minuten täglich meditieren",
              symbol: "sparkles",
              color: "pink", duration: 21)
    ]
}
