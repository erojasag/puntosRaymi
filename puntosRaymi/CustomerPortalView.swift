//
//  CustomerPortalView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI

struct CustomerPortalView: View {
    let customer: Customer
    @Environment(AuthManager.self) private var authManager

    var sortedTransactions: [PointTransaction] {
        customer.transactions.sorted { $0.date > $1.date }
    }

    var tierColor: Color {
        switch customer.tier {
        case .bronze: return Color(red: 0.72, green: 0.45, blue: 0.2)
        case .silver: return Color(white: 0.55)
        case .gold:   return Color(red: 0.85, green: 0.65, blue: 0.1)
        }
    }

    var body: some View {
        ZStack {
            Color(UIColor.systemGray6).ignoresSafeArea()

            VStack(spacing: 0) {
                portalHeader
                ScrollView {
                    VStack(spacing: 16) {
                        membershipCard
                        if customer.tier != .gold {
                            tierProgressCard
                        }
                        historySection
                    }
                    .padding(.horizontal)
                    .padding(.top, 16)
                    .padding(.bottom, 32)
                }
            }
        }
    }

    // MARK: - Header

    private var portalHeader: some View {
        HStack {
            Button(action: { authManager.logout() }) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.title3)
                    .foregroundColor(.appRed)
            }
            Spacer()
            Text("My Account")
                .font(.headline)
            Spacer()
            Image(systemName: "chevron.left").opacity(0)
        }
        .padding(.horizontal)
        .padding(.vertical, 14)
        .background(Color.white)
    }

    // MARK: - Membership Card

    private var membershipCard: some View {
        ZStack(alignment: .topTrailing) {
            // Background gradient
            LinearGradient(
                colors: [Color.appRed, Color.appRed.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .cornerRadius(20)

            // Decorative circle
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 160, height: 160)
                .offset(x: 40, y: -40)

            VStack(alignment: .leading, spacing: 0) {
                // Tier badge
                HStack {
                    Label(customer.tier.rawValue, systemImage: customer.tier.icon)
                        .font(.caption.bold())
                        .foregroundColor(tierColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white)
                        .cornerRadius(20)
                    Spacer()
                    Text("member since \(customer.memberSince.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                }

                Spacer().frame(height: 20)

                // Name
                Text(customer.name)
                    .font(.title2.bold())
                    .foregroundColor(.white)

                if !customer.phone.isEmpty {
                    Text(customer.phone)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }

                Spacer().frame(height: 20)

                // Points
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(customer.totalPoints)")
                        .font(.system(size: 52, weight: .bold))
                        .foregroundColor(.white)
                    Text("points")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.bottom, 6)
                }
            }
            .padding(22)
        }
        .frame(height: 210)
    }

    // MARK: - Tier Progress

    private var tierProgressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Progress to \(nextTierName)", systemImage: "chart.line.uptrend.xyaxis")
                    .font(.subheadline.bold())
                Spacer()
                if let pts = customer.pointsToNextTier {
                    Text("\(pts) pts away")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(UIColor.systemGray5))
                        .frame(height: 10)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color.appRed, Color.appRed.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: geo.size.width * min(customer.tierProgress, 1.0),
                            height: 10
                        )
                        .animation(.easeOut(duration: 0.6), value: customer.tierProgress)
                }
            }
            .frame(height: 10)

            HStack {
                Text(customer.tier.rawValue)
                    .font(.caption2)
                    .foregroundColor(.gray)
                Spacer()
                Text(nextTierName)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
    }

    private var nextTierName: String {
        switch customer.tier {
        case .bronze: return "Silver"
        case .silver: return "Gold"
        case .gold:   return "Gold"
        }
    }

    // MARK: - History

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Transaction History", systemImage: "clock.fill")
                .font(.title3.bold())

            if sortedTransactions.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.largeTitle)
                            .foregroundColor(Color.appRed.opacity(0.3))
                        Text("No transactions yet")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 30)
                    Spacer()
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(sortedTransactions) { tx in
                        TransactionRowView(transaction: tx)
                    }
                }
            }
        }
    }
}
