//
//  AuthManager.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import Foundation
import SwiftData
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import GoogleSignIn

// MARK: - Auth Errors

enum AuthError: LocalizedError {
    case invalidAdminCode
    case passwordMismatch
    case weakPassword
    case noRootViewController
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .invalidAdminCode:      return "Invalid admin code."
        case .passwordMismatch:      return "Passwords do not match."
        case .weakPassword:          return "Password must be at least 6 characters."
        case .noRootViewController:  return "Could not present Google Sign-In."
        case .unknown(let msg):      return msg
        }
    }
}

// MARK: - Auth Manager

@Observable
final class AuthManager {

    private(set) var firebaseUser: FirebaseAuth.User? = nil
    private(set) var userRole: UserRole? = nil
    private(set) var isLoadingRole: Bool = false

    var isLoggedIn: Bool  { firebaseUser != nil && userRole != nil }
    var isAdmin: Bool     { userRole == .admin }
    var userEmail: String? { firebaseUser?.email }

    private var authStateHandle: AuthStateDidChangeListenerHandle?
    private let db = Firestore.firestore()
    private let adminCode = "RAYMI2024"

    init() {
        authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor [weak self] in
                self?.firebaseUser = user
                if let user {
                    await self?.fetchRole(uid: user.uid)
                } else {
                    self?.userRole = nil
                }
            }
        }
    }

    deinit {
        if let handle = authStateHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    // MARK: - Role

    private func fetchRole(uid: String) async {
        isLoadingRole = true
        defer { isLoadingRole = false }
        do {
            let doc = try await db.collection("users").document(uid).getDocument()
            if let raw = doc.data()?["role"] as? String {
                userRole = UserRole(rawValue: raw) ?? .customer
            }
        } catch {
            print("AuthManager: failed to fetch role — \(error.localizedDescription)")
        }
    }

    // MARK: - Email / Password Login

    func login(email: String, password: String) async throws {
        do {
            try await Auth.auth().signIn(withEmail: email, password: password)
        } catch let error as NSError {
            throw AuthError.unknown(error.localizedDescription)
        }
    }

    // MARK: - Google Sign-In

    func signInWithGoogle(modelContext: ModelContext) async throws {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw AuthError.unknown("Firebase not configured.")
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        let rootVC = await UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?
            .rootViewController

        guard let rootVC else { throw AuthError.noRootViewController }

        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)

        guard let idToken = result.user.idToken?.tokenString else {
            throw AuthError.unknown("Missing Google ID token.")
        }

        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )

        let authResult = try await Auth.auth().signIn(with: credential)
        let uid      = authResult.user.uid
        let name     = result.user.profile?.name ?? ""
        let email    = result.user.profile?.email ?? ""

        // Create Firestore user doc on first sign-in
        let doc = try await db.collection("users").document(uid).getDocument()
        if !doc.exists {
            try await db.collection("users").document(uid).setData([
                "role":      UserRole.customer.rawValue,
                "email":     email,
                "name":      name,
                "createdAt": Timestamp(date: Date())
            ])

            // Link or create SwiftData Customer
            let normalized = email.lowercased()
            let fetch = FetchDescriptor<Customer>(
                predicate: #Predicate<Customer> { $0.email == normalized }
            )
            if (try? modelContext.fetch(fetch))?.first == nil {
                let customer = Customer(name: name, email: normalized, phone: "")
                modelContext.insert(customer)
                try? modelContext.save()
            }
        }
    }

    // MARK: - Register

    func register(
        name: String,
        email: String,
        phone: String,
        password: String,
        confirmPassword: String,
        role: UserRole,
        adminCode: String = "",
        modelContext: ModelContext
    ) async throws {
        guard password.count >= 6 else { throw AuthError.weakPassword }
        guard password == confirmPassword else { throw AuthError.passwordMismatch }
        if role == .admin && adminCode != self.adminCode {
            throw AuthError.invalidAdminCode
        }

        let normalized = email.lowercased().trimmingCharacters(in: .whitespaces)

        let result: AuthDataResult
        do {
            result = try await Auth.auth().createUser(withEmail: normalized, password: password)
        } catch let error as NSError {
            throw AuthError.unknown(error.localizedDescription)
        }

        let uid = result.user.uid

        try await db.collection("users").document(uid).setData([
            "role":      role.rawValue,
            "email":     normalized,
            "name":      name,
            "createdAt": Timestamp(date: Date())
        ])

        if role == .customer {
            let fetch = FetchDescriptor<Customer>(
                predicate: #Predicate<Customer> { $0.email == normalized }
            )
            if (try? modelContext.fetch(fetch))?.first == nil {
                let customer = Customer(name: name, email: normalized, phone: phone)
                modelContext.insert(customer)
                try? modelContext.save()
            }
        }
    }

    // MARK: - Logout

    func logout() {
        try? Auth.auth().signOut()
        GIDSignIn.sharedInstance.signOut()
    }
}
