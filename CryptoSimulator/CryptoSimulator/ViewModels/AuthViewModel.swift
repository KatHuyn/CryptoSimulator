//
//  AuthViewModel.swift
//  CryptoSimulator
//
//  Xu ly dang nhap, dang ky, dang xuat voi Firebase Auth
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseFirestoreSwift

@MainActor
class AuthViewModel: ObservableObject {
    @Published var userSession: FirebaseAuth.User?
    @Published var currentUser: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    
    init() {
        self.userSession = Auth.auth().currentUser
        Task {
            await fetchUser()
        }
    }
    
    // MARK: - Dang Nhap
    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            self.userSession = result.user
            await fetchUser()
        } catch let nsError as NSError {
            print("Authentication Error: \(nsError)")
            print("Error Code: \(nsError.code)")
            print("Error Domain: \(nsError.domain)")
            print("Error UserInfo: \(nsError.userInfo)")
            
            if let authErrorCode = AuthErrorCode.Code(rawValue: nsError.code) {
                switch authErrorCode {
                case .internalError:
                    self.errorMessage = "Lỗi nội bộ Firebase. Vui lòng kiểm tra lại cấu hình."
                case .invalidEmail:
                    self.errorMessage = "Email không hợp lệ."
                case .wrongPassword:
                    self.errorMessage = "Sai mật khẩu."
                case .userNotFound:
                    self.errorMessage = "Không tìm thấy tài khoản với email này."
                case .networkError:
                    self.errorMessage = "Lỗi kết nối mạng. Vui lòng kiểm tra internet."
                default:
                    self.errorMessage = "Đăng nhập thất bại: \(nsError.localizedDescription)"
                }
            } else {
                self.errorMessage = "Đăng nhập thất bại: \(nsError.localizedDescription)"
            }
        } catch {
             self.errorMessage = "Đăng nhập thất bại: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    // MARK: - Dang Ky
    func signUp(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            self.userSession = result.user
            
            // Tao ho so voi $10,000 von
            let newUser = UserProfile.create(uid: result.user.uid, email: email)
            try await createUserProfile(user: newUser)
            
            self.currentUser = newUser
        } catch {
            self.errorMessage = "Dang ky that bai: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    // MARK: - Dang Xuat
    func signOut() {
        do {
            try Auth.auth().signOut()
            self.userSession = nil
            self.currentUser = nil
        } catch {
            self.errorMessage = "Dang xuat that bai: \(error.localizedDescription)"
        }
    }
    
    // MARK: - Lay Thong Tin Nguoi Dung
    func fetchUser() async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        do {
            let document = try await db.collection("users").document(uid).getDocument()
            self.currentUser = try document.data(as: UserProfile.self)
        } catch {
            print("Error fetching user: \(error)")
        }
    }
    
    // MARK: - Tao Ho So Nguoi Dung
    private func createUserProfile(user: UserProfile) async throws {
        guard let uid = user.id else { return }
        try db.collection("users").document(uid).setData(from: user)
    }
    
    // MARK: - Cap Nhat So Du
    func updateBalance(newBalance: Double) async {
        guard let uid = userSession?.uid else { return }
        
        do {
            try await db.collection("users").document(uid).updateData([
                "balance": newBalance
            ])
            self.currentUser?.balance = newBalance
        } catch {
            print("Error updating balance: \(error)")
        }
    }
    
    // MARK: - Cai Dat Lai Game (chi reset so du)
    func resetAccount() {
        if var user = currentUser {
            user.balance = 10000.0
            currentUser = user
            saveUserToFirestore(user: user)
        }
    }
    
    // MARK: - Cai Dat Lai Tai Khoan Hoan Toan (xoa moi du lieu)
    func resetAccountCompletely() async {
        guard let uid = userSession?.uid else { return }
        
        isLoading = true
        
        do {
            // 1. Xoa tat ca holdings
            let holdingsSnapshot = try await db.collection("users").document(uid).collection("holdings").getDocuments()
            for doc in holdingsSnapshot.documents {
                try await doc.reference.delete()
            }
            
            // 2. Xoa tat ca giao dich
            let transactionsSnapshot = try await db.collection("users").document(uid).collection("transactions").getDocuments()
            for doc in transactionsSnapshot.documents {
                try await doc.reference.delete()
            }
            
            // 3. Xoa tat ca lenh gioi han
            let ordersSnapshot = try await db.collection("users").document(uid).collection("limitOrders").getDocuments()
            for doc in ordersSnapshot.documents {
                try await doc.reference.delete()
            }
            
            // 4. Khoi phuc ho so nguoi dung ve trang thai ban dau
            try await db.collection("users").document(uid).updateData([
                "balance": 10000.0,
                "favorites": [],
                "equityHistory": []
            ])
            
            // 5. Cap nhat cuc bo
            currentUser?.balance = 10000.0
            
            print("Account reset completely!")
            
        } catch {
            print("Error resetting account: \(error)")
        }
        
        isLoading = false
    }
    
    private func saveUserToFirestore(user: UserProfile) {
        guard let uid = user.id else { return }
        do {
            try db.collection("users").document(uid).setData(from: user)
        } catch {
            print("Error saving user data: \(error)")
        }
    }
}
