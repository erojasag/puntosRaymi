//
//  Models.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import Foundation
import SwiftData

enum TransactionType: String, Codable {
    case earn = "earn"
    case redeem = "redeem"
}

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
}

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
