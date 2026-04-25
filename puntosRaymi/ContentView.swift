//
//  ContentView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var authManager = AuthManager()

    var body: some View {
        Group {
            if authManager.firebaseUser == nil {
                LoginView()
            } else if authManager.isLoadingRole || authManager.userRole == nil {
                loadingView
            } else if authManager.isAdmin {
                AdminTabView()
            } else {
                CustomerPortalWrapper()
            }
        }
        .environment(authManager)
    }

    private var loadingView: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView().tint(.appRed).scaleEffect(1.4)
                Text("Loading...").font(.subheadline).foregroundColor(.gray)
            }
        }
    }
}

// MARK: - Admin Tab

struct AdminTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }
            CustomerListView()
                .tabItem { Label("Customers", systemImage: "person.2.fill") }
            AdminSettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
        }
        .tint(.appRed)
    }
}

// MARK: - Customer Portal Wrapper

/// Looks up the logged-in user's Customer record in SwiftData by email.
struct CustomerPortalWrapper: View {
    @Environment(AuthManager.self) private var authManager
    @Query private var customers: [Customer]

    var matchedCustomer: Customer? {
        guard let email = authManager.userEmail else { return nil }
        return customers.first { $0.email.lowercased() == email.lowercased() }
    }

    var body: some View {
        if let customer = matchedCustomer {
            CustomerPortalView(customer: customer)
        } else {
            noProfileView
        }
    }

    private var noProfileView: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .font(.system(size: 60))
                    .foregroundColor(Color.appRed.opacity(0.4))
                Text("No profile found")
                    .font(.title3.bold())
                Text("Ask your store admin to add your email address as a customer.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                Button("Sign Out") { authManager.logout() }
                    .buttonStyle(.borderedProminent)
                    .tint(.appRed)
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Customer.self, PointTransaction.self], inMemory: true)
}
