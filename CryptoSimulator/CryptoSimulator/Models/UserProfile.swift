//
//  UserProfile.swift
//  CryptoSimulator
//
//  Model cho thong tin nguoi dung
//

import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift

struct UserProfile: Codable {
    @DocumentID var id: String?
    let email: String
    var balance: Double
    let createdAt: Date
    
    // Von ban dau
    static let initialBalance: Double = 10000.0
    
    // Tao nguoi dung moi voi $10,000 von
    static func create(uid: String, email: String) -> UserProfile {
        return UserProfile(
            id: uid,
            email: email,
            balance: initialBalance,
            createdAt: Date()
        )
    }
}
