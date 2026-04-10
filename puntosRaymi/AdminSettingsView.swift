//
//  AdminSettingsView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI
import SwiftData

struct AdminSettingsView: View {
    @Environment(AuthManager.self) private var authManager
    @Query private var customers: [Customer]
    @Query private var transactions: [PointTransaction]
    @State private var showSignOutAlert = false

    var totalPointsIssued: Int {
        transactions.filter { $0.type == .earn }.reduce(0) { $0 + $1.points }
    }

    var totalPointsRedeemed: Int {
        transactions.filter { $0.type == .redeem }.reduce(0) { $0 + $1.points }
    }

    var body: some View {
        NavigationStack {
            List {
                // App summary
                Section {
                    summaryRow(label: "Total Customers", value: "\(customers.count)", icon: "person.2.fill", color: .appRed)
                    summaryRow(label: "Points Issued", value: "\(totalPointsIssued)", icon: "plus.circle.fill", color: .green)
                    summaryRow(label: "Points Redeemed", value: "\(totalPointsRedeemed)", icon: "minus.circle.fill", color: .orange)
                    summaryRow(label: "Active Points", value: "\(customers.reduce(0) { $0 + $1.totalPoints })", icon: "star.fill", color: .appRed)
                } header: {
                    Text("Summary")
                }

                // Tier thresholds
                Section {
                    tierRow(tier: .bronze, range: "0 – 499 pts")
                    tierRow(tier: .silver, range: "500 – 1,999 pts")
                    tierRow(tier: .gold, range: "2,000+ pts")
                } header: {
                    Text("Loyalty Tiers")
                }

                // App info
                Section {
                    LabeledContent("App", value: "puntosRaymi")
                    LabeledContent("Version", value: "1.0.0")
                } header: {
                    Text("About")
                }

                // Sign out
                Section {
                    Button(role: .destructive) {
                        showSignOutAlert = true
                    } label: {
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Sign Out", isPresented: $showSignOutAlert) {
                Button("Sign Out", role: .destructive) { authManager.logout() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Return to the home screen?")
            }
        }
    }

    private func summaryRow(label: String, value: String, icon: String, color: Color) -> some View {
        HStack {
            Label(label, systemImage: icon)
                .foregroundColor(color)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundColor(.black)
        }
    }

    private func tierRow(tier: CustomerTier, range: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: tier.icon)
                .foregroundColor(tierColor(tier))
                .frame(width: 24)
            Text(tier.rawValue)
                .fontWeight(.medium)
            Spacer()
            Text(range)
                .font(.caption)
                .foregroundColor(.gray)
        }
    }

    private func tierColor(_ tier: CustomerTier) -> Color {
        switch tier {
        case .bronze: return Color(red: 0.72, green: 0.45, blue: 0.2)
        case .silver: return Color(white: 0.55)
        case .gold:   return Color(red: 0.85, green: 0.65, blue: 0.1)
        }
    }
}
