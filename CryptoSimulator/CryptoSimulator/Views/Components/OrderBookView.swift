//
//  OrderBookView.swift
//  CryptoSimulator
//
//  Hien thi So Lenh gia lap
//

import SwiftUI

struct OrderBookView: View {
    let currentPrice: Double
    let symbol: String
    
    @State private var bidOrders: [OrderBookEntry] = []
    @State private var askOrders: [OrderBookEntry] = []
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 8) {
            // Tieu de
            HStack {
                Text("So Lenh")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(Color.themeForeground)
                
                Spacer()
                
                Text(symbol)
                    .font(.caption2)
                    .foregroundColor(Color.themeSecondaryText)
            }
            
            // Tieu de cot
            HStack {
                Text("Gia")
                    .font(.caption2)
                    .foregroundColor(Color.themeSecondaryText)
                Spacer()
                Text("So Luong")
                    .font(.caption2)
                    .foregroundColor(Color.themeSecondaryText)
            }
            
            // Lenh Ban (Do)
            VStack(spacing: 2) {
                ForEach(askOrders.prefix(5).reversed()) { order in
                    OrderRowView(order: order, isBid: false, maxAmount: maxOrderAmount)
                }
            }
            
            // Chi bao Gia hien tai
            HStack {
                Spacer()
                Text(formatPrice(currentPrice))
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.themeAccent)
                Spacer()
            }
            .padding(.vertical, 4)
            .background(Color.themeAccent.opacity(0.1))
            .cornerRadius(4)
            
            // Lenh Mua (Xanh)
            VStack(spacing: 2) {
                ForEach(bidOrders.prefix(5)) { order in
                    OrderRowView(order: order, isBid: true, maxAmount: maxOrderAmount)
                }
            }
        }
        .padding(12)
        .background(Color.themeSecondaryBackground)
        .cornerRadius(12)
        .onAppear {
            generateInitialOrders()
            startOrderUpdates()
        }
        .onDisappear {
            stopOrderUpdates()
        }
    }
    
    // So luong toi da de tinh do rong thanh
    var maxOrderAmount: Double {
        let allAmounts = (bidOrders + askOrders).map { $0.amount }
        return allAmounts.max() ?? 1
    }
    
    // MARK: - Tao lenh ban dau
    func generateInitialOrders() {
        bidOrders = (0..<5).map { i in
            let priceOffset = Double(i + 1) * (currentPrice * 0.001)
            return OrderBookEntry(
                price: currentPrice - priceOffset,
                amount: Double.random(in: 0.1...2.0)
            )
        }
        
        askOrders = (0..<5).map { i in
            let priceOffset = Double(i + 1) * (currentPrice * 0.001)
            return OrderBookEntry(
                price: currentPrice + priceOffset,
                amount: Double.random(in: 0.1...2.0)
            )
        }
    }
    
    // MARK: - Bat dau cap nhat thoi gian thuc
    func startOrderUpdates() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.2)) {
                updateOrders()
            }
        }
    }
    
    func stopOrderUpdates() {
        timer?.invalidate()
        timer = nil
    }
    
    // MARK: - Cap nhat lenh ngau nhien
    func updateOrders() {
        // Ngau nhien cap nhat so luong mot so lenh
        for i in bidOrders.indices {
            if Bool.random() {
                bidOrders[i].amount = max(0.01, bidOrders[i].amount + Double.random(in: -0.3...0.3))
            }
        }
        
        for i in askOrders.indices {
            if Bool.random() {
                askOrders[i].amount = max(0.01, askOrders[i].amount + Double.random(in: -0.3...0.3))
            }
        }
    }
    
    func formatPrice(_ price: Double) -> String {
        if price >= 1000 {
            return String(format: "%.2f", price)
        } else if price >= 1 {
            return String(format: "%.4f", price)
        } else {
            return String(format: "%.6f", price)
        }
    }
}

// MARK: - Model Muc So Lenh
struct OrderBookEntry: Identifiable {
    let id = UUID()
    var price: Double
    var amount: Double
}

// MARK: - Dong Lenh Rieng Le
struct OrderRowView: View {
    let order: OrderBookEntry
    let isBid: Bool
    let maxAmount: Double
    
    private var barWidth: CGFloat {
        let ratio = order.amount / maxAmount
        return CGFloat(ratio)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: isBid ? .leading : .trailing) {
                // Thanh nen
                Rectangle()
                    .fill(isBid ? Color.themeGreen.opacity(0.2) : Color.themeRed.opacity(0.2))
                    .frame(width: geometry.size.width * barWidth)
                
                // Noi dung
                HStack {
                    Text(formatPrice(order.price))
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(isBid ? Color.themeGreen : Color.themeRed)
                    
                    Spacer()
                    
                    Text(String(format: "%.4f", order.amount))
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(Color.themeForeground)
                }
                .padding(.horizontal, 4)
            }
        }
        .frame(height: 18)
    }
    
    func formatPrice(_ price: Double) -> String {
        if price >= 1000 {
            return String(format: "%.2f", price)
        } else if price >= 1 {
            return String(format: "%.4f", price)
        } else {
            return String(format: "%.6f", price)
        }
    }
}

struct OrderBookView_Previews: PreviewProvider {
    static var previews: some View {
        OrderBookView(currentPrice: 45000, symbol: "BTC")
            .frame(width: 200)
            .padding()
            .background(Color.themeBackground)
            .preferredColorScheme(.dark)
    }
}
