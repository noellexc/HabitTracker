//
//  ContentView.swift
//  HabitTracker
//
//  Created by Noelle  on 29.11.26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                TodayView()
            }
            .tabItem {
                Label("Heute", systemImage: "checkmark.circle")
            }

            NavigationStack {
                DiscoverView()
            }
            .tabItem {
                Label("Entdecken", systemImage: "magnifyingglass")
            }
        }
    }
}
