//
//  ContentView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            CustomerListView()
                .tabItem {
                    Label("Customers", systemImage: "person.2.fill")
                }
        }
        .tint(.appRed)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Customer.self, PointTransaction.self], inMemory: true)
}
