//
//  Models.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import Foundation
import SwiftData

// MARK: - Enums

enum TransactionType: String, Codable {
    case earn = "earn"
    case redeem = "redeem"
}

enum UserRole: String, Codable {
    case admin = "admin"
    case customer = "customer"
}

enum CustomerTier: String {
    case bronze = "Bronze"
    case silver = "Silver"
    case gold   = "Gold"

    var icon: String {
        switch self {
        case .bronze: return "medal"
        case .silver: return "medal.fill"
        case .gold:   return "crown.fill"
        }
    }

    var pointsRequired: Int {
        switch self {
        case .bronze: return 0
        case .silver: return 500
        case .gold:   return 2000
        }
    }

    var nextTierPoints: Int? {
        switch self {
        case .bronze: return 500
        case .silver: return 2000
        case .gold:   return nil
        }
    }
}

// MARK: - Customer

@Model
final class Customer {
    var name: String
    var email: String
    var phone: String
    var totalPoints: Int
    var memberSince: Date
    @Relationship(deleteRule: .cascade) var transactions: [PointTransaction] = []

    init(name: String, email: String = "", phone: String = "") {
        self.name = name
        self.email = email
        self.phone = phone
        self.totalPoints = 0
        self.memberSince = Date()
    }

    var initials: String {
        let parts = name.trimmingCharacters(in: .whitespaces).split(separator: " ")
        return parts.prefix(2).compactMap { $0.first }.map { String($0) }.joined().uppercased()
    }

    var tier: CustomerTier {
        switch totalPoints {
        case 0..<500:    return .bronze
        case 500..<2000: return .silver
        default:         return .gold
        }
    }

    var tierProgress: Double {
        guard let next = tier.nextTierPoints else { return 1.0 }
        let current = tier.pointsRequired
        return Double(totalPoints - current) / Double(next - current)
    }

    var pointsToNextTier: Int? {
        tier.nextTierPoints.map { $0 - totalPoints }
    }
}

// MARK: - PointTransaction

@Model
final class PointTransaction {
    var points: Int
    var type: TransactionType
    var note: String
    var date: Date
    var customer: Customer?

    init(points: Int, type: TransactionType, note: String = "", customer: Customer) {
        self.points = points
        self.type = type
        self.note = note
        self.date = Date()
        self.customer = customer
    }
}
