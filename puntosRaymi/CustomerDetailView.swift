//
//  CustomerDetailView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI
import SwiftData

struct CustomerDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let customer: Customer
    @State private var showEarnPoints = false
    @State private var showRedeemPoints = false
    @State private var showDeleteAlert = false

    var sortedTransactions: [PointTransaction] {
        customer.transactions.sorted { $0.date > $1.date }
    }

    var body: some View {
        ZStack {
            Color(UIColor.systemGray6).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    pointsCard
                    actionButtons
                    transactionHistory
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle(customer.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(role: .destructive) { showDeleteAlert = true } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.appRed)
                }
            }
        }
        .sheet(isPresented: $showEarnPoints) {
            EarnPointsView(customer: customer)
        }
        .sheet(isPresented: $showRedeemPoints) {
            RedeemPointsView(customer: customer)
        }
        .alert("Delete Customer", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                modelContext.delete(customer)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete \(customer.name) and all their points history.")
        }
    }

    private var pointsCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Points")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                    Text("\(customer.totalPoints)")
                        .font(.system(size: 56, weight: .bold))
                        .foregroundColor(.white)
                }
                Spacer()
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.white.opacity(0.25))
            }

            Divider().background(Color.white.opacity(0.3))

            HStack {
                Label(
                    customer.email.isEmpty ? "No email" : customer.email,
                    systemImage: "envelope"
                )
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
                .lineLimit(1)

                Spacer()

                Label(
                    customer.memberSince.formatted(date: .abbreviated, time: .omitted),
                    systemImage: "calendar"
                )
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.appRed, Color.appRed.opacity(0.75)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button(action: { showEarnPoints = true }) {
                Label("Earn Points", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(Color.appRed)
                    .cornerRadius(14)
            }

            Button(action: { showRedeemPoints = true }) {
                Label("Redeem", systemImage: "gift.fill")
                    .font(.headline)
                    .foregroundColor(.appRed)
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(Color.white)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.appRed, lineWidth: 2)
                    )
            }
            .disabled(customer.totalPoints == 0)
            .opacity(customer.totalPoints == 0 ? 0.5 : 1)
        }
    }

    private var transactionHistory: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("History")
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

struct TransactionRowView: View {
    let transaction: PointTransaction

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(transaction.type == .earn
                          ? Color.green.opacity(0.12)
                          : Color.appRed.opacity(0.12))
                    .frame(width: 42, height: 42)
                Image(systemName: transaction.type == .earn
                      ? "plus.circle.fill"
                      : "minus.circle.fill")
                    .foregroundColor(transaction.type == .earn ? .green : .appRed)
                    .font(.title3)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.note.isEmpty
                     ? (transaction.type == .earn ? "Points earned" : "Points redeemed")
                     : transaction.note)
                    .font(.subheadline)
                    .foregroundColor(.black)
                Text(transaction.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            Text("\(transaction.type == .earn ? "+" : "-")\(transaction.points)")
                .font(.headline.bold())
                .foregroundColor(transaction.type == .earn ? .green : .appRed)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
    }
}
