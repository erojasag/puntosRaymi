//
//  LoginView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI

struct LoginView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(\.modelContext) private var modelContext

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String? = nil
    @State private var isLoading = false
    @State private var showPassword = false
    @State private var showRegister = false

    var isValid: Bool {
        !email.trimmingCharacters(in: .whitespaces).isEmpty && !password.isEmpty
    }

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    Spacer().frame(height: 60)

                    // Logo
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.appRed)
                                .frame(width: 90, height: 90)
                            Image(systemName: "star.fill")
                                .font(.system(size: 44))
                                .foregroundColor(.white)
                        }
                        Text("puntosRaymi")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.appRed)
                        Text("Sign in to your account")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }

                    Spacer().frame(height: 44)

                    // Fields
                    VStack(spacing: 0) {
                        HStack(spacing: 12) {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.appRed).frame(width: 20).padding(.leading, 16)
                            TextField("Email address", text: $email)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding(.vertical, 16).padding(.trailing, 16)
                        }

                        Divider().padding(.leading, 48)

                        HStack(spacing: 12) {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.appRed).frame(width: 20).padding(.leading, 16)
                            Group {
                                if showPassword {
                                    TextField("Password", text: $password)
                                } else {
                                    SecureField("Password", text: $password)
                                }
                            }
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .padding(.vertical, 16)
                            Button(action: { showPassword.toggle() }) {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.gray)
                            }
                            .padding(.trailing, 16)
                        }
                    }
                    .background(Color(UIColor.systemGray6))
                    .cornerRadius(14)
                    .padding(.horizontal, 24)

                    // Error
                    if let error = errorMessage {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.circle.fill")
                            Text(error)
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal, 24)
                        .padding(.top, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Spacer().frame(height: 24)

                    // Login button
                    Button(action: login) {
                        Group {
                            if isLoading {
                                ProgressView().tint(.white)
                            } else {
                                Text("Sign In").font(.headline)
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .background(isValid ? Color.appRed : Color.gray.opacity(0.4))
                        .cornerRadius(14)
                    }
                    .disabled(!isValid || isLoading)
                    .padding(.horizontal, 24)

                    Spacer().frame(height: 12)

                    // Divider
                    HStack(spacing: 12) {
                        Rectangle().frame(height: 1).foregroundColor(Color(UIColor.systemGray4))
                        Text("or").font(.caption).foregroundColor(.gray)
                        Rectangle().frame(height: 1).foregroundColor(Color(UIColor.systemGray4))
                    }
                    .padding(.horizontal, 24)

                    Spacer().frame(height: 12)

                    // Google Sign-In button
                    Button(action: signInWithGoogle) {
                        HStack(spacing: 10) {
                            Image(systemName: "globe")
                                .font(.headline)
                                .foregroundColor(.black)
                            Text("Sign in with Google")
                                .font(.headline)
                                .foregroundColor(.black)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color(UIColor.systemGray4), lineWidth: 1.5)
                        )
                    }
                    .disabled(isLoading)
                    .padding(.horizontal, 24)

                    Spacer().frame(height: 20)

                    // Register link
                    HStack(spacing: 4) {
                        Text("Don't have an account?").foregroundColor(.gray)
                        Button("Register") { showRegister = true }
                            .foregroundColor(.appRed).fontWeight(.semibold)
                    }
                    .font(.subheadline)

                    Spacer().frame(height: 40)
                }
            }
        }
        .sheet(isPresented: $showRegister) {
            RegisterView()
        }
    }

    private func signInWithGoogle() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await authManager.signInWithGoogle(modelContext: modelContext)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    private func login() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await authManager.login(email: email, password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
