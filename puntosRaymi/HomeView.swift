//
//  HomeView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(sort: \Customer.totalPoints, order: .reverse) private var customers: [Customer]
    @Query(sort: \PointTransaction.date, order: .reverse) private var transactions: [PointTransaction]
    @State private var showingAddCustomer = false

    var totalPointsIssued: Int {
        transactions.filter { $0.type == .earn }.reduce(0) { $0 + $1.points }
    }

    var totalPointsRedeemed: Int {
        transactions.filter { $0.type == .redeem }.reduce(0) { $0 + $1.points }
    }

    var recentTransactions: [PointTransaction] {
        Array(transactions.prefix(5))
    }

    var topCustomers: [Customer] {
        Array(customers.prefix(3))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGray6).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        heroCard
                        statsGrid
                        if !topCustomers.isEmpty {
                            topCustomersSection
                        }
                        if !recentTransactions.isEmpty {
                            recentActivitySection
                        }
                        if customers.isEmpty {
                            emptyState
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingAddCustomer) {
                AddCustomerView()
            }
        }
    }

    // MARK: - Hero Card

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("puntosRaymi")
                        .font(.title.bold())
                        .foregroundColor(.white)
                    Text("Loyalty Points Tracker")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                Spacer()
                Button(action: { showingAddCustomer = true }) {
                    Image(systemName: "person.badge.plus")
                        .font(.title2)
                        .foregroundColor(.appRed)
                        .frame(width: 44, height: 44)
                        .background(Color.white)
                        .clipShape(Circle())
                }
            }

            Divider().background(Color.white.opacity(0.3))

            HStack(spacing: 0) {
                heroStat(label: "Customers", value: "\(customers.count)")
                Divider()
                    .frame(height: 32)
                    .background(Color.white.opacity(0.3))
                    .padding(.horizontal, 16)
                heroStat(label: "Points Issued", value: "\(totalPointsIssued)")
                Divider()
                    .frame(height: 32)
                    .background(Color.white.opacity(0.3))
                    .padding(.horizontal, 16)
                heroStat(label: "Redeemed", value: "\(totalPointsRedeemed)")
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.appRed, Color.appRed.opacity(0.78)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .padding(.top, 8)
    }

    private func heroStat(label: String, value: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.title2.bold())
                .foregroundColor(.white)
            Text(label)
                .font(.caption2)
                .foregroundColor(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        HStack(spacing: 12) {
            statCard(
                title: "Active Points",
                value: "\(customers.reduce(0) { $0 + $1.totalPoints })",
                icon: "star.fill",
                color: .appRed
            )
            statCard(
                title: "Transactions",
                value: "\(transactions.count)",
                icon: "arrow.left.arrow.right.circle.fill",
                color: .indigo
            )
        }
    }

    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            Spacer()
            Text(value)
                .font(.title.bold())
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, minHeight: 110, alignment: .leading)
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
    }

    // MARK: - Top Customers

    private var topCustomersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Top Customers", icon: "trophy.fill")

            VStack(spacing: 8) {
                ForEach(Array(topCustomers.enumerated()), id: \.element.id) { index, customer in
                    NavigationLink(destination: CustomerDetailView(customer: customer)) {
                        TopCustomerRow(customer: customer, rank: index + 1)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Recent Activity

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Recent Activity", icon: "clock.fill")

            VStack(spacing: 8) {
                ForEach(recentTransactions) { tx in
                    RecentActivityRow(transaction: tx)
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "star.circle")
                .font(.system(size: 56))
                .foregroundColor(Color.appRed.opacity(0.3))
            Text("No customers yet")
                .font(.title3.bold())
                .foregroundColor(.gray)
            Text("Add your first customer to start tracking loyalty points.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            Button("Add Customer") { showingAddCustomer = true }
                .buttonStyle(.borderedProminent)
                .tint(.appRed)
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(16)
    }
}

// MARK: - Supporting Views

struct SectionHeader: View {
    let title: String
    let icon: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(.appRed)
                .font(.subheadline)
            Text(title)
                .font(.title3.bold())
        }
    }
}

struct TopCustomerRow: View {
    let customer: Customer
    let rank: Int

    private var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return Color(white: 0.7)
        case 3: return Color(red: 0.8, green: 0.5, blue: 0.2)
        default: return .gray
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(rankColor.opacity(0.2))
                    .frame(width: 32, height: 32)
                Text("\(rank)")
                    .font(.headline.bold())
                    .foregroundColor(rankColor)
            }

            ZStack {
                Circle()
                    .fill(Color.appRed)
                    .frame(width: 42, height: 42)
                Text(customer.initials.isEmpty ? "?" : customer.initials)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(customer.name)
                    .font(.subheadline.bold())
                    .foregroundColor(.black)
                Text("\(customer.transactions.count) transactions")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            Text("\(customer.totalPoints) pts")
                .font(.subheadline.bold())
                .foregroundColor(.appRed)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct RecentActivityRow: View {
    let transaction: PointTransaction

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(transaction.type == .earn
                          ? Color.green.opacity(0.12)
                          : Color.appRed.opacity(0.12))
                    .frame(width: 38, height: 38)
                Image(systemName: transaction.type == .earn
                      ? "plus.circle.fill"
                      : "minus.circle.fill")
                    .foregroundColor(transaction.type == .earn ? .green : .appRed)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.customer?.name ?? "Unknown")
                    .font(.subheadline.bold())
                    .foregroundColor(.black)
                Text(transaction.note.isEmpty
                     ? (transaction.type == .earn ? "Points earned" : "Points redeemed")
                     : transaction.note)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(transaction.type == .earn ? "+" : "-")\(transaction.points)")
                    .font(.subheadline.bold())
                    .foregroundColor(transaction.type == .earn ? .green : .appRed)
                Text(transaction.date.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
    }
}
