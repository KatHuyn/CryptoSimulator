//
//  TransactionHistoryView.swift
//  CryptoSimulator
//
//  Man hinh Lich su Giao dich voi cac tab cho Lenh Cho va Lich su
//

import SwiftUI

// MARK: - Enum Tab Lich su
enum HistoryTab: String, CaseIterable {
    case openOrders = "Lenh Cho"
    case tradeHistory = "Lich Su"
}

struct TransactionHistoryView: View {
    @EnvironmentObject var portfolioVM: PortfolioViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var limitOrderVM: LimitOrderViewModel
    
    @State private var selectedTab: HistoryTab = .tradeHistory
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.themeBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    // Bo chon Tab
                    tabPicker
                        .padding(.horizontal)
                    
                    // Noi dung
                    if selectedTab == .openOrders {
                        openOrdersView
                    } else {
                        if portfolioVM.transactions.isEmpty {
                            emptyState
                        } else {
                            transactionList
                        }
                    }
                }
            }
            .navigationTitle("Lich Su")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        authVM.signOut()
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.red)
                    }
                }
            }
            .onAppear {
                UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor.white]
                UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.white]
                
                Task {
                    await portfolioVM.loadTransactions()
                }
            }
        }
    }
    
    // MARK: - Bo chon Tab
    var tabPicker: some View {
        HStack(spacing: 0) {
            ForEach(HistoryTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 8) {
                        HStack(spacing: 4) {
                            Text(tab.rawValue)
                                .font(.subheadline)
                                .fontWeight(selectedTab == tab ? .bold : .medium)
                            
                            // Badge so luong lenh cho
                            if tab == .openOrders && !limitOrderVM.pendingOrders.isEmpty {
                                Text("\(limitOrderVM.pendingOrders.count)")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.themeAccent)
                                    .foregroundColor(.black)
                                    .cornerRadius(8)
                            }
                        }
                        .foregroundColor(selectedTab == tab ? Color.themeAccent : Color.themeSecondaryText)
                        
                        // Chi bao
                        Rectangle()
                            .fill(selectedTab == tab ? Color.themeAccent : Color.clear)
                            .frame(height: 2)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - Man hinh Lenh Cho
    var openOrdersView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if limitOrderVM.pendingOrders.isEmpty {
                    VStack(spacing: 20) {
                        Spacer().frame(height: 40)
                        
                        Image(systemName: "clock.badge.checkmark")
                            .font(.system(size: 60))
                            .foregroundColor(Color.themeSecondaryText)
                        
                        Text("Khong co lenh cho")
                            .font(.headline)
                            .foregroundColor(Color.themeForeground)
                        
                        Text("Dat lenh gioi han (Limit Order) tu\nman hinh giao dich de theo doi tai day")
                            .font(.subheadline)
                            .foregroundColor(Color.themeSecondaryText)
                            .multilineTextAlignment(.center)
                        
                        // Huong dan
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Cach dat Lenh Cho:")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(Color.themeAccent)
                            
                            HStack(alignment: .top, spacing: 8) {
                                Text("1.")
                                    .font(.caption)
                                Text("Vao tab Thi Truong, chon coin")
                                    .font(.caption)
                            }
                            HStack(alignment: .top, spacing: 8) {
                                Text("2.")
                                    .font(.caption)
                                Text("Chon \"Lenh Cho\" thay vi \"Lenh Thi Truong\"")
                                    .font(.caption)
                            }
                            HStack(alignment: .top, spacing: 8) {
                                Text("3.")
                                    .font(.caption)
                                Text("Nhap gia mong muon va so luong")
                                    .font(.caption)
                            }
                            HStack(alignment: .top, spacing: 8) {
                                Text("4.")
                                    .font(.caption)
                                Text("Lenh se tu dong khop khi gia dat muc dat!")
                                    .font(.caption)
                            }
                        }
                        .foregroundColor(Color.themeSecondaryText)
                        .padding()
                        .background(Color.themeSecondaryBackground)
                        .cornerRadius(12)
                        .padding(.horizontal)
                        
                        Spacer()
                    }
                } else {
                    ForEach(limitOrderVM.pendingOrders) { order in
                        LimitOrderRowView(
                            order: order,
                            currentPrice: marketVM.getPrice(for: order.cryptoId)
                        ) {
                            limitOrderVM.cancelOrder(order)
                        }
                    }
                }
            }
            .padding()
            .padding(.bottom, 80)
        }
    }
    
    // MARK: - Trang thai Trong
    var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 60))
                .foregroundColor(Color.themeSecondaryText)
            
            Text("Chua co giao dich nao")
                .font(.headline)
                .foregroundColor(Color.themeForeground)
            
            Text("Cac giao dich mua/ban cua ban\nse hien thi o day")
                .font(.subheadline)
                .foregroundColor(Color.themeSecondaryText)
                .multilineTextAlignment(.center)
            
            Spacer()
        }
    }
    
    // MARK: - Danh sach Giao dich
    var transactionList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(portfolioVM.transactions) { transaction in
                    TransactionRowView(transaction: transaction)
                }
            }
            .padding()
            .padding(.bottom, 80)
        }
    }
}

// MARK: - Dong Lenh Gioi han
struct LimitOrderRowView: View {
    let order: LimitOrder
    let currentPrice: Double
    let onCancel: () -> Void
    
    var isBuy: Bool {
        order.type == .buy
    }
    
    // Khoang cach gia tu gia hien tai
    var priceDistance: Double {
        guard currentPrice > 0 else { return 0 }
        return ((order.targetPrice - currentPrice) / currentPrice) * 100
    }
    
    // Tien do khop (gan muc tieu = tien do cao hon)
    var fillProgress: Double {
        let distance = abs(priceDistance)
        return max(0, min(1, 1 - distance / 20))
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Bieu tuong
                ZStack {
                    Circle()
                        .fill(isBuy ? Color.themeGreen.opacity(0.1) : Color.themeRed.opacity(0.1))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: isBuy ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundColor(isBuy ? Color.themeGreen : Color.themeRed)
                }
                
                // Thong tin
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(isBuy ? "MUA" : "BAN")
                            .font(.caption)
                            .fontWeight(.bold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(isBuy ? Color.themeGreen : Color.themeRed)
                            .foregroundColor(.white)
                            .cornerRadius(4)
                        
                        Text(order.cryptoSymbol)
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(Color.themeForeground)
                    }
                    
                    Text(order.cryptoName)
                        .font(.caption)
                        .foregroundColor(Color.themeSecondaryText)
                }
                
                Spacer()
                
                // Gia va so luong
                VStack(alignment: .trailing, spacing: 4) {
                    Text(String(format: "$%.2f", order.targetPrice))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(Color.themeForeground)
                    
                    Text("\(String(format: "%.4f", order.quantity)) \(order.cryptoSymbol)")
                        .font(.caption)
                        .foregroundColor(Color.themeSecondaryText)
                }
            }
            
            // Phan tien do
            VStack(spacing: 4) {
                HStack {
                    Text("Gia hien tai: \(String(format: "$%.2f", currentPrice))")
                        .font(.caption2)
                        .foregroundColor(Color.themeSecondaryText)
                    
                    Spacer()
                    
                    let distanceText = priceDistance > 0 ? "cao hon" : "thap hon"
                    Text("\(String(format: "%.1f", abs(priceDistance)))% \(distanceText)")
                        .font(.caption2)
                        .foregroundColor(fillProgress > 0.8 ? Color.themeNeonGreen : Color.themeAccent)
                }
                
                // Thanh tien do
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Nen
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.themeSecondaryBackground)
                        
                        // Tien do
                        RoundedRectangle(cornerRadius: 2)
                            .fill(isBuy ? Color.themeGreen : Color.themeRed)
                            .frame(width: geometry.size.width * CGFloat(fillProgress))
                    }
                }
                .frame(height: 4)
                
                // Thoi gian tao
                HStack {
                    Text("Dat luc: \(formatDate(order.createdAt))")
                        .font(.caption2)
                        .foregroundColor(Color.themeSecondaryText)
                    
                    Spacer()
                    
                    if fillProgress > 0.8 {
                        HStack(spacing: 4) {
                            Image(systemName: "bolt.fill")
                                .font(.caption2)
                            Text("Sap khop!")
                        }
                        .font(.caption2)
                        .foregroundColor(Color.themeNeonGreen)
                    }
                }
            }
            
            // Nut Huy
            Button {
                onCancel()
            } label: {
                Text("Huy Lenh")
                    .font(.caption)
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.themeSecondaryBackground)
                    .foregroundColor(Color.themeRed)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color.themeSecondaryBackground.opacity(0.5))
        .cornerRadius(16)
    }
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm dd/MM"
        return formatter.string(from: date)
    }
}

// MARK: - Dong Giao dich
struct TransactionRowView: View {
    let transaction: Transaction
    
    var isBuy: Bool {
        transaction.type == .buy
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Bieu tuong
            ZStack {
                Circle()
                    .fill(isBuy ? Color.themeGreen.opacity(0.1) : Color.themeRed.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: isBuy ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                    .font(.title2)
                    .foregroundColor(isBuy ? Color.themeGreen : Color.themeRed)
            }
            
            // Thong tin
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(isBuy ? "MUA" : "BAN")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(isBuy ? Color.themeGreen : Color.themeRed)
                    
                    Text(transaction.cryptoSymbol)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(Color.themeForeground)
                }
                
                Text(transaction.formattedDate)
                    .font(.caption)
                    .foregroundColor(Color.themeSecondaryText)
            }
            
            Spacer()
            
            // So luong
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%@$%.2f", isBuy ? "-" : "+", transaction.totalValue))
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(isBuy ? Color.themeForeground : Color.themeNeonGreen)
                
                Text("\(formatQuantity(transaction.quantity)) @ \(formatPrice(transaction.price))")
                    .font(.caption)
                    .foregroundColor(Color.themeSecondaryText)
            }
        }
        .padding()
        .background(Color.themeSecondaryBackground)
        .cornerRadius(12)
    }
    
    func formatQuantity(_ qty: Double) -> String {
        if qty >= 1 {
            return String(format: "%.2f", qty)
        } else {
            return String(format: "%.4f", qty)
        }
    }
    
    func formatPrice(_ price: Double) -> String {
        if price >= 1 {
            return String(format: "$%.2f", price)
        } else if price >= 0.0001 {
            return String(format: "$%.4f", price)
        } else {
            return String(format: "$%.8f", price)
        }
    }
}

struct TransactionHistoryView_Previews: PreviewProvider {
    static var previews: some View {
        TransactionHistoryView()
            .environmentObject(PortfolioViewModel())
            .environmentObject(AuthViewModel())
            .environmentObject(MarketViewModel())
            .environmentObject(LimitOrderViewModel())
    }
}
