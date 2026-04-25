//
//  EarnPointsView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI
import SwiftData

struct EarnPointsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let customer: Customer
    @State private var pointsText = ""
    @State private var note = ""

    var points: Int { Int(pointsText) ?? 0 }
    var isValid: Bool { points > 0 }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGray6).ignoresSafeArea()

                VStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text("Adding to")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                        Text(customer.name)
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        Text("\(customer.totalPoints) current points")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(Color.appRed)
                    .cornerRadius(16)
                    .padding(.horizontal)
                    .padding(.top, 12)

                    VStack(spacing: 0) {
                        HStack(spacing: 12) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.appRed)
                                .frame(width: 20)
                                .padding(.leading, 16)
                            TextField("Points to add", text: $pointsText)
                                .keyboardType(.numberPad)
                                .font(.headline)
                                .padding(.vertical, 14)
                        }
                        Divider().padding(.leading, 48)
                        HStack(spacing: 12) {
                            Image(systemName: "note.text")
                                .foregroundColor(.appRed)
                                .frame(width: 20)
                                .padding(.leading, 16)
                            TextField("Note (optional)", text: $note)
                                .padding(.vertical, 14)
                                .padding(.trailing, 16)
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(14)
                    .padding(.horizontal)

                    if isValid {
                        HStack {
                            Text("New balance:")
                                .foregroundColor(.gray)
                            Spacer()
                            Text("\(customer.totalPoints + points) points")
                                .font(.headline.bold())
                                .foregroundColor(.appRed)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.appLightRed)
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }

                    Spacer()

                    Button(action: save) {
                        Text(points > 0 ? "Add \(points) Points" : "Add Points")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .background(isValid ? Color.appRed : Color.gray.opacity(0.4))
                            .cornerRadius(14)
                    }
                    .disabled(!isValid)
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Earn Points")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.appRed)
                }
            }
        }
    }

    private func save() {
        let tx = PointTransaction(points: points, type: .earn, note: note, customer: customer)
        customer.transactions.append(tx)
        customer.totalPoints += points
        modelContext.insert(tx)
        dismiss()
    }
}
