//
//  AddCustomerView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI
import SwiftData

struct AddCustomerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var initials: String {
        let parts = name.trimmingCharacters(in: .whitespaces).split(separator: " ")
        return parts.prefix(2).compactMap { $0.first }.map { String($0) }.joined().uppercased()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGray6).ignoresSafeArea()

                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(Color.appRed)
                            .frame(width: 80, height: 80)
                        Text(initials.isEmpty ? "?" : initials)
                            .font(.title.bold())
                            .foregroundColor(.white)
                    }
                    .padding(.top, 24)

                    VStack(spacing: 0) {
                        FormField(
                            icon: "person.fill",
                            placeholder: "Full Name *",
                            text: $name
                        )
                        Divider().padding(.leading, 48)
                        FormField(
                            icon: "phone.fill",
                            placeholder: "Phone Number",
                            text: $phone,
                            keyboard: .phonePad
                        )
                        Divider().padding(.leading, 48)
                        FormField(
                            icon: "envelope.fill",
                            placeholder: "Email (optional)",
                            text: $email,
                            keyboard: .emailAddress
                        )
                    }
                    .background(Color.white)
                    .cornerRadius(14)
                    .padding(.horizontal)

                    Spacer()
                }
            }
            .navigationTitle("New Customer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.appRed)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .foregroundColor(isValid ? .appRed : .gray)
                        .disabled(!isValid)
                }
            }
        }
    }

    private func save() {
        let customer = Customer(
            name: name.trimmingCharacters(in: .whitespaces),
            email: email.trimmingCharacters(in: .whitespaces),
            phone: phone.trimmingCharacters(in: .whitespaces)
        )
        modelContext.insert(customer)
        dismiss()
    }
}

struct FormField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.appRed)
                .frame(width: 20)
                .padding(.leading, 16)
            TextField(placeholder, text: $text)
                .keyboardType(keyboard)
                .padding(.vertical, 14)
                .padding(.trailing, 16)
        }
    }
}
