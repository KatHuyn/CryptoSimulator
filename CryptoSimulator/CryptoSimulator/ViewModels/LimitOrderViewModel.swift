//
//  LimitOrderViewModel.swift
//  CryptoSimulator
//
//  ViewModel quan ly Lenh Gioi Han voi Firebase sync
//

import Foundation
import FirebaseFirestore
import FirebaseFirestoreSwift

@MainActor
class LimitOrderViewModel: ObservableObject {
    @Published var limitOrders: [LimitOrder] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    // MARK: - Lay lenh dang cho
    var pendingOrders: [LimitOrder] {
        limitOrders.filter { $0.status == .pending }
    }
    
    // MARK: - Lay lenh da khop
    var filledOrders: [LimitOrder] {
        limitOrders.filter { $0.status == .filled }
    }
    
    // MARK: - Tai Lenh Gioi Han tu Firebase
    func loadLimitOrders(userId: String) async {
        isLoading = true
        
        do {
            let snapshot = try await db.collection("users")
                .document(userId)
                .collection("limitOrders")
                .whereField("status", isEqualTo: LimitOrderStatus.pending.rawValue)
                .order(by: "createdAt", descending: true)
                .getDocuments()
            
            limitOrders = snapshot.documents.compactMap { doc in
                try? doc.data(as: LimitOrder.self)
            }
            
            isLoading = false
        } catch {
            print("Error loading limit orders: \(error)")
            isLoading = false
        }
    }
    
    // MARK: - Lang nghe cap nhat thoi gian thuc
    func startListening(userId: String) {
        listener = db.collection("users")
            .document(userId)
            .collection("limitOrders")
            .whereField("status", isEqualTo: LimitOrderStatus.pending.rawValue)
            .addSnapshotListener { [weak self] (snapshot: QuerySnapshot?, error: Error?) in
                guard let documents = snapshot?.documents else { return }
                
                let orders: [LimitOrder] = documents.compactMap { doc in
                    try? doc.data(as: LimitOrder.self)
                }
                
                // Cap nhat tren luong chinh
                DispatchQueue.main.async { [weak self] in
                    self?.limitOrders = orders
                }
            }
    }
    
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    // MARK: - Tao Lenh Mua Gioi Han
    func createBuyOrder(
        userId: String,
        crypto: Cryptocurrency,
        quantity: Double,
        targetPrice: Double
    ) -> Bool {
        let newOrder = LimitOrder(
            userId: userId,
            cryptoId: crypto.id,
            cryptoSymbol: crypto.symbol,
            cryptoName: crypto.name,
            type: .buy,
            quantity: quantity,
            targetPrice: targetPrice,
            createdAt: Date(),
            status: .pending
        )
        
        // Luu vao Firebase
        saveOrderToFirebase(order: newOrder, userId: userId)
        
        // Them vao cuc bo
        limitOrders.insert(newOrder, at: 0)
        successMessage = "Da dat lenh mua \(crypto.symbol) @ \(String(format: "$%.2f", targetPrice))"
        return true
    }
    
    // MARK: - Tao Lenh Ban Gioi Han
    func createSellOrder(
        userId: String,
        crypto: Cryptocurrency,
        quantity: Double,
        targetPrice: Double
    ) -> Bool {
        let newOrder = LimitOrder(
            userId: userId,
            cryptoId: crypto.id,
            cryptoSymbol: crypto.symbol,
            cryptoName: crypto.name,
            type: .sell,
            quantity: quantity,
            targetPrice: targetPrice,
            createdAt: Date(),
            status: .pending
        )
        
        // Luu vao Firebase
        saveOrderToFirebase(order: newOrder, userId: userId)
        
        // Them vao cuc bo
        limitOrders.insert(newOrder, at: 0)
        successMessage = "Da dat lenh ban \(crypto.symbol) @ \(String(format: "$%.2f", targetPrice))"
        return true
    }
    
    // MARK: - Luu lenh vao Firebase
    private func saveOrderToFirebase(order: LimitOrder, userId: String) {
        let docRef = db.collection("users")
            .document(userId)
            .collection("limitOrders")
            .document(order.id)
        
        // Chuyen doi sang dictionary thu cong
        let data: [String: Any] = [
            "id": order.id,
            "userId": order.userId,
            "cryptoId": order.cryptoId,
            "cryptoSymbol": order.cryptoSymbol,
            "cryptoName": order.cryptoName,
            "type": order.type.rawValue,
            "quantity": order.quantity,
            "targetPrice": order.targetPrice,
            "createdAt": Timestamp(date: order.createdAt),
            "status": order.status.rawValue
        ]
        
        docRef.setData(data) { error in
            if let error = error {
                print("Error saving limit order: \(error)")
            }
        }
    }
    
    // MARK: - Huy Lenh
    func cancelOrder(_ order: LimitOrder) {
        // Xoa khoi cuc bo truoc
        if let index = limitOrders.firstIndex(where: { $0.id == order.id }) {
            limitOrders.remove(at: index)
        }
        
        // Cap nhat trang thai tren Firebase (fire and forget)
        db.collection("users")
            .document(order.userId)
            .collection("limitOrders")
            .document(order.id)
            .updateData(["status": LimitOrderStatus.cancelled.rawValue]) { error in
                if let error = error {
                    print("Error cancelling order: \(error)")
                }
            }
    }
    
    // MARK: - Kiem Tra va Khop Lenh
    func checkAndFillOrders(
        marketVM: MarketViewModel,
        portfolioVM: PortfolioViewModel,
        authVM: AuthViewModel
    ) async {
        for index in limitOrders.indices {
            guard limitOrders[index].status == .pending else { continue }
            
            let order = limitOrders[index]
            let currentPrice = marketVM.getPrice(for: order.cryptoId)
            
            if order.shouldFill(currentPrice: currentPrice) {
                // Tim crypto tu thi truong
                guard let crypto = marketVM.getCrypto(by: order.cryptoId) else { continue }
                
                // Thuc hien giao dich
                var success = false
                if order.type == .buy {
                    success = await portfolioVM.buy(crypto: crypto, quantity: order.quantity, authVM: authVM)
                } else {
                    success = await portfolioVM.sell(crypto: crypto, quantity: order.quantity, authVM: authVM)
                }
                
                if success {
                    // Cap nhat trang thai cuc bo
                    limitOrders[index].status = .filled
                    limitOrders[index].filledAt = Date()
                    
                    // Luu orderId de dung sau
                    let orderId = order.id
                    let orderUserId = order.userId
                    
                    // Cap nhat Firebase (fire and forget)
                    db.collection("users")
                        .document(orderUserId)
                        .collection("limitOrders")
                        .document(orderId)
                        .updateData([
                            "status": LimitOrderStatus.filled.rawValue,
                            "filledAt": Timestamp(date: Date())
                        ]) { error in
                            if let error = error {
                                print("Error updating order status: \(error)")
                            }
                        }
                    
                    // Xoa khoi cuc bo sau 2 giay
                    scheduleOrderRemoval(orderId: orderId)
                }
            }
        }
    }
    
    // Ham ho tro xoa lenh sau thoi gian tre
    private func scheduleOrderRemoval(orderId: String) {
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            self?.limitOrders.removeAll { $0.id == orderId }
        }
    }
    
    // MARK: - Reset lenh cuc bo
    func resetLocalOrders() {
        limitOrders.removeAll()
        successMessage = nil
        errorMessage = nil
    }
}
