//
//  PortfolioViewModel.swift
//  CryptoSimulator
//
//  Quan ly vi, mua/ban, va lich su giao dich
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseFirestoreSwift

@MainActor
class PortfolioViewModel: ObservableObject {
    @Published var holdings: [Holding] = []
    @Published var transactions: [Transaction] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var equityHistory: [Double] = [] // Lich su gia tri danh muc cho duong von chu so huu
    
    private let maxEquityHistoryPoints = 50 // Giu toi da 50 diem
    
    private let db = Firestore.firestore()
    
    var userId: String? {
        Auth.auth().currentUser?.uid
    }
    
    // MARK: - Tinh tong gia tri danh muc dau tu
    func totalPortfolioValue(marketVM: MarketViewModel) -> Double {
        var total = 0.0
        for holding in holdings {
            let price = marketVM.getPrice(for: holding.cryptoId)
            total += holding.currentValue(at: price)
        }
        return total
    }
    
    // MARK: - Tinh tong loi/lo
    func totalProfitLoss(marketVM: MarketViewModel) -> Double {
        var total = 0.0
        for holding in holdings {
            let price = marketVM.getPrice(for: holding.cryptoId)
            total += holding.profitLoss(at: price)
        }
        return total
    }
    
    // MARK: - Ghi lai gia tri danh muc cho duong von chu so huu
    func recordEquitySnapshot(marketVM: MarketViewModel, balance: Double) {
        let portfolioValue = totalPortfolioValue(marketVM: marketVM)
        let totalValue = portfolioValue + balance
        
        equityHistory.append(totalValue)
        
        // Giu diem toi da
        if equityHistory.count > maxEquityHistoryPoints {
            equityHistory.removeFirst()
        }
        
        // Luu vao Firebase
        saveEquityHistory()
    }
    
    // MARK: - Luu lich su von chu so huu vao Firebase
    func saveEquityHistory() {
        guard let uid = userId else { return }
        
        db.collection("users").document(uid).updateData([
            "equityHistory": equityHistory
        ]) { error in
            if let error = error {
                print("Error saving equity history: \(error)")
            }
        }
    }
    
    // MARK: - Tai lich su von chu so huu tu Firebase
    func loadEquityHistory() async {
        guard let uid = userId else { return }
        
        do {
            let doc = try await db.collection("users").document(uid).getDocument()
            if let data = doc.data(), let history = data["equityHistory"] as? [Double] {
                self.equityHistory = history
            }
        } catch {
            print("Error loading equity history: \(error)")
        }
    }
    
    // MARK: - Khoi tao lich su von chu so huu voi gia tri ban dau
    func initializeEquityHistory(initialBalance: Double) {
        if equityHistory.isEmpty {
            // Tao du lieu gia lap cho 7 ngay qua
            for i in 0..<7 {
                let variation = Double.random(in: -500...500)
                let value = initialBalance + variation * Double(i) / 7
                equityHistory.append(max(value, initialBalance * 0.9))
            }
            // Luu du lieu ban dau
            saveEquityHistory()
        }
    }
    
    // MARK: - Tai holdings tu Firestore
    func loadHoldings() async {
        guard let uid = userId else { return }
        isLoading = true
        
        do {
            let snapshot = try await db.collection("users").document(uid).collection("holdings").getDocuments()
            self.holdings = snapshot.documents.compactMap { doc in
                try? doc.data(as: Holding.self)
            }
        } catch {
            print("Error loading holdings: \(error)")
        }
        
        isLoading = false
    }
    
    // MARK: - Tai lich su giao dich
    func loadTransactions() async {
        guard let uid = userId else { return }
        
        do {
            let snapshot = try await db.collection("users").document(uid)
                .collection("transactions")
                .order(by: "timestamp", descending: true)
                .limit(to: 50)
                .getDocuments()
            
            self.transactions = snapshot.documents.compactMap { doc in
                try? doc.data(as: Transaction.self)
            }
        } catch {
            print("Error loading transactions: \(error)")
        }
    }
    
    // MARK: - MUA crypto
    func buy(crypto: Cryptocurrency, quantity: Double, authVM: AuthViewModel) async -> Bool {
        guard let uid = userId else { return false }
        guard let currentBalance = authVM.currentUser?.balance else { return false }
        
        let totalCost = crypto.currentPrice * quantity
        
        // Kiem tra du so du
        if totalCost > currentBalance {
            errorMessage = "Khong du so du! Can $\(String(format: "%.2f", totalCost))"
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // 1. Tru so du
            let newBalance = currentBalance - totalCost
            await authVM.updateBalance(newBalance: newBalance)
            
            // 2. Cap nhat hoac tao holding
            await updateHolding(cryptoId: crypto.id, cryptoName: crypto.name, cryptoSymbol: crypto.symbol, quantity: quantity, price: crypto.currentPrice, isBuy: true)
            
            // 3. Luu giao dich
            let transaction = Transaction(
                type: .buy,
                cryptoId: crypto.id,
                cryptoSymbol: crypto.symbol,
                quantity: quantity,
                price: crypto.currentPrice,
                totalValue: totalCost,
                timestamp: Date()
            )
            _ = try db.collection("users").document(uid).collection("transactions").addDocument(from: transaction)
            
            // 4. Tai lai du lieu
            await loadHoldings()
            await loadTransactions()
            
            successMessage = "Da mua \(String(format: "%.4f", quantity)) \(crypto.symbol)!"
            isLoading = false
            return true
            
        } catch {
            errorMessage = "Loi mua: \(error.localizedDescription)"
            isLoading = false
            return false
        }
    }
    
    // MARK: - BAN crypto
    func sell(crypto: Cryptocurrency, quantity: Double, authVM: AuthViewModel) async -> Bool {
        guard let uid = userId else { return false }
        guard let currentBalance = authVM.currentUser?.balance else { return false }
        
        // Kiem tra du coin
        guard let holding = holdings.first(where: { $0.cryptoId == crypto.id }) else {
            errorMessage = "Ban khong co \(crypto.symbol) de ban!"
            return false
        }
        
        if quantity > holding.quantity {
            errorMessage = "Khong du \(crypto.symbol)! Ban chi co \(String(format: "%.4f", holding.quantity))"
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let totalValue = crypto.currentPrice * quantity
            
            // 1. Cong so du
            let newBalance = currentBalance + totalValue
            await authVM.updateBalance(newBalance: newBalance)
            
            // 2. Cap nhat holding
            await updateHolding(cryptoId: crypto.id, cryptoName: crypto.name, cryptoSymbol: crypto.symbol, quantity: -quantity, price: crypto.currentPrice, isBuy: false)
            
            // 3. Luu giao dich
            let transaction = Transaction(
                type: .sell,
                cryptoId: crypto.id,
                cryptoSymbol: crypto.symbol,
                quantity: quantity,
                price: crypto.currentPrice,
                totalValue: totalValue,
                timestamp: Date()
            )
            _ = try db.collection("users").document(uid).collection("transactions").addDocument(from: transaction)
            
            // 4. Tai lai du lieu
            await loadHoldings()
            await loadTransactions()
            
            successMessage = "Da ban \(String(format: "%.4f", quantity)) \(crypto.symbol)!"
            isLoading = false
            return true
            
        } catch {
            errorMessage = "Loi ban: \(error.localizedDescription)"
            isLoading = false
            return false
        }
    }
    
    // MARK: - Cap nhat holding
    private func updateHolding(cryptoId: String, cryptoName: String, cryptoSymbol: String, quantity: Double, price: Double, isBuy: Bool) async {
        guard let uid = userId else { return }
        
        let holdingRef = db.collection("users").document(uid).collection("holdings").document(cryptoId)
        
        do {
            let doc = try await holdingRef.getDocument()
            
            if doc.exists, var existingHolding = try? doc.data(as: Holding.self) {
                // Da co holding, cap nhat
                if isBuy {
                    // Tinh gia mua trung binh moi
                    let totalCost = existingHolding.averageBuyPrice * existingHolding.quantity + price * quantity
                    let newQuantity = existingHolding.quantity + quantity
                    let newAvgPrice = totalCost / newQuantity
                    
                    existingHolding.quantity = newQuantity
                    existingHolding.averageBuyPrice = newAvgPrice
                } else {
                    // Ban: chi giam so luong
                    existingHolding.quantity += quantity // so luong da am
                }
                
                if existingHolding.quantity <= 0 {
                    // Het coin, xoa holding
                    try await holdingRef.delete()
                } else {
                    try holdingRef.setData(from: existingHolding)
                }
            } else if isBuy {
                // Chua co holding, tao moi (chi khi mua)
                let newHolding = Holding(
                    cryptoId: cryptoId,
                    cryptoName: cryptoName,
                    cryptoSymbol: cryptoSymbol,
                    quantity: quantity,
                    averageBuyPrice: price
                )
                try holdingRef.setData(from: newHolding)
            }
        } catch {
            print("Error updating holding: \(error)")
        }
    }
    
    // MARK: - Lay so luong coin dang nam giu
    func getHoldingQuantity(for cryptoId: String) -> Double {
        return holdings.first { $0.cryptoId == cryptoId }?.quantity ?? 0
    }
    
    // MARK: - Reset Danh muc
    func resetPortfolio() {
        holdings.removeAll()
        // Trong ung dung thuc te se xoa collection Firestore
    }
}
