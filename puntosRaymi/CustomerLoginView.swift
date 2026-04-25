//
//  RegisterView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI

struct RegisterView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var selectedRole: UserRole = .customer
    @State private var adminCode = ""
    @State private var showAdminCode = false
    @State private var errorMessage: String? = nil
    @State private var isLoading = false
    @State private var showPassword = false

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        password.count >= 6 &&
        password == confirmPassword &&
        (selectedRole == .customer || !adminCode.isEmpty)
    }

    var initials: String {
        let parts = name.trimmingCharacters(in: .whitespaces).split(separator: " ")
        return parts.prefix(2).compactMap { $0.first }.map { String($0) }.joined().uppercased()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemGray6).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Avatar
                        ZStack {
                            Circle().fill(Color.appRed).frame(width: 72, height: 72)
                            Text(initials.isEmpty ? "?" : initials)
                                .font(.title2.bold()).foregroundColor(.white)
                        }
                        .padding(.top, 16)

                        // Role picker
                        VStack(spacing: 0) {
                            Picker("Role", selection: $selectedRole) {
                                Text("Customer").tag(UserRole.customer)
                                Text("Admin").tag(UserRole.admin)
                            }
                            .pickerStyle(.segmented)
                            .padding(14)
                        }
                        .background(Color.white)
                        .cornerRadius(14)
                        .padding(.horizontal)

                        // Personal info
                        formCard {
                            FormField(icon: "person.fill", placeholder: "Full Name *", text: $name)
                            Divider().padding(.leading, 48)
                            FormField(icon: "phone.fill", placeholder: "Phone Number", text: $phone, keyboard: .phonePad)
                            Divider().padding(.leading, 48)
                            FormField(icon: "envelope.fill", placeholder: "Email Address *", text: $email, keyboard: .emailAddress)
                        }

                        // Password
                        formCard {
                            passwordRow("Password (min. 6 chars) *", text: $password)
                            Divider().padding(.leading, 48)
                            passwordRow("Confirm Password *", text: $confirmPassword)
                        }

                        // Admin code field
                        if selectedRole == .admin {
                            formCard {
                                FormField(icon: "lock.shield.fill", placeholder: "Admin Code *", text: $adminCode)
                            }
                        }

                        // Password match
                        if !confirmPassword.isEmpty {
                            HStack(spacing: 6) {
                                Image(systemName: password == confirmPassword
                                      ? "checkmark.circle.fill" : "xmark.circle.fill")
                                Text(password == confirmPassword
                                     ? "Passwords match" : "Passwords do not match")
                            }
                            .font(.caption)
                            .foregroundColor(password == confirmPassword ? .green : .red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                        }

                        // Error
                        if let error = errorMessage {
                            HStack(spacing: 6) {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(error)
                            }
                            .font(.caption)
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                        }

                        // Register button
                        Button(action: register) {
                            Group {
                                if isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("Create Account").font(.headline)
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .background(isValid ? Color.appRed : Color.gray.opacity(0.4))
                            .cornerRadius(14)
                        }
                        .disabled(!isValid || isLoading)
                        .padding(.horizontal)

                        Spacer().frame(height: 20)
                    }
                }
            }
            .navigationTitle("Create Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(.appRed)
                }
            }
        }
    }

    // MARK: - Helpers

    private func formCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) { content() }
            .background(Color.white)
            .cornerRadius(14)
            .padding(.horizontal)
    }

    private func passwordRow(_ placeholder: String, text: Binding<String>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .foregroundColor(.appRed).frame(width: 20).padding(.leading, 16)
            Group {
                if showPassword {
                    TextField(placeholder, text: text)
                } else {
                    SecureField(placeholder, text: text)
                }
            }
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .padding(.vertical, 14)
            Button(action: { showPassword.toggle() }) {
                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                    .foregroundColor(.gray)
            }
            .padding(.trailing, 16)
        }
    }

    private func register() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await authManager.register(
                    name: name.trimmingCharacters(in: .whitespaces),
                    email: email,
                    phone: phone,
                    password: password,
                    confirmPassword: confirmPassword,
                    role: selectedRole,
                    adminCode: adminCode,
                    modelContext: modelContext
                )
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
