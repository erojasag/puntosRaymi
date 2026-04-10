//
//  ContentView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        CustomerListView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Customer.self, PointTransaction.self], inMemory: true)
}
