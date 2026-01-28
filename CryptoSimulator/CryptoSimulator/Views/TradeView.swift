//
//  TradeView.swift
//  CryptoSimulator
//
//  Mua/Ban crypto voi OrderBook, Thanh truot va Lenh cho
//

import SwiftUI

// MARK: - Loai Lenh
enum OrderType: String, CaseIterable {
    case market = "Lenh Thi Truong"
    case limit = "Lenh Cho"
}

struct TradeView: View {
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var portfolioVM: PortfolioViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var limitOrderVM: LimitOrderViewModel
    @Environment(\.dismiss) var dismiss
    
    let crypto: Cryptocurrency
    
    @State private var isBuying = true
    @State private var quantity: String = ""
    @State private var sliderValue: Double = 0
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isSuccess = false
    @State private var showConfirmation = false
    
    // Trang thai Lenh cho
    @State private var orderType: OrderType = .market
    @State private var limitPrice: String = ""
    
    // Lay gia thoi gian thuc
    var currentPrice: Double {
        marketVM.getPrice(for: crypto.id)
    }
    
    // Gia gioi han (neu la lenh cho)
    var targetPrice: Double {
        if orderType == .limit, let price = Double(limitPrice) {
            return price
        }
        return currentPrice
    }
    
    // Tinh tong cong
    var totalValue: Double {
        (Double(quantity) ?? 0) * targetPrice
    }
    
    // So du hien tai
    var balance: Double {
        authVM.currentUser?.balance ?? 0
    }
    
    // So luong dang nam giu
    var holdingQuantity: Double {
        portfolioVM.getHoldingQuantity(for: crypto.id)
    }
    
    // So luong toi da co the mua/ban
    var maxQuantity: Double {
        if isBuying {
            return targetPrice > 0 ? balance / targetPrice : 0
        } else {
            return holdingQuantity
        }
    }
    
    // Kiem tra co the giao dich khong
    var canTrade: Bool {
        guard let qty = Double(quantity), qty > 0 else { return false }
        
        // Kiem tra gia gioi han neu la lenh cho
        if orderType == .limit {
            guard let price = Double(limitPrice), price > 0 else { return false }
        }
        
        if isBuying {
            return totalValue <= balance
        } else {
            return qty <= holdingQuantity
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.themeBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header coin voi bieu do
                        coinHeader
                        
                        // Chuyen doi Mua/Ban
                        tradeToggle
                        
                        // Chuyen doi Loai Lenh (Thi truong / Gioi han)
                        orderTypeToggle
                        
                        // Order Book & Phan Nhap lieu
                        HStack(alignment: .top, spacing: 12) {
                            // Order Book (Trai)
                            OrderBookView(currentPrice: currentPrice, symbol: crypto.symbol)
                                .frame(width: 160)
                            
                            // Phan Nhap lieu (Phai)
                            VStack(spacing: 16) {
                                // Nhap gia gioi han (neu la lenh cho)
                                if orderType == .limit {
                                    limitPriceInput
                                }
                                
                                quantityInput
                                sliderInput
                            }
                        }
                        
                        // Thong tin giao dich
                        tradeInfo
                        
                        Spacer(minLength: 20)
                        
                        // Nut xac nhan
                        confirmButton
                    }
                    .padding()
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle(isBuying ? "Mua \(crypto.symbol)" : "Ban \(crypto.symbol)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Dong") {
                        dismiss()
                    }
                    .foregroundColor(Color.themeAccent)
                }
            }
            .alert(alertMessage, isPresented: $showAlert) {
                Button("OK") {
                    if isSuccess {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showConfirmation) {
                ConfirmationSheetView(
                    isBuying: isBuying,
                    cryptoSymbol: crypto.symbol,
                    cryptoName: crypto.name,
                    quantity: Double(quantity) ?? 0,
                    price: targetPrice,
                    onConfirm: {
                        showConfirmation = false
                        if orderType == .market {
                            executeTrade()
                        } else {
                            createLimitOrder()
                        }
                    },
                    onCancel: {
                        showConfirmation = false
                    }
                )
            }
            .onChange(of: sliderValue) { _ in
                updateQuantityFromSlider()
            }
            .onChange(of: isBuying) { _ in
                // Reset when switching mode
                quantity = ""
                sliderValue = 0
            }
            .onAppear {
                // Set default limit price = current price
                limitPrice = String(format: "%.2f", currentPrice)
            }
        }
    }
    
    // MARK: - Chuyen doi Loai Lenh
    var orderTypeToggle: some View {
        HStack(spacing: 0) {
            ForEach(OrderType.allCases, id: \.self) { type in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        orderType = type
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: type == .market ? "bolt.fill" : "clock.fill")
                            .font(.caption)
                        Text(type.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(orderType == type ? Color.themeAccent : Color.clear)
                    .foregroundColor(orderType == type ? .black : Color.themeSecondaryText)
                }
            }
        }
        .background(Color.themeSecondaryBackground)
        .cornerRadius(10)
    }
    
    // MARK: - Nhap Gia Gioi han
    var limitPriceInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Gia Dat Lenh")
                    .font(.caption)
                    .foregroundColor(Color.themeSecondaryText)
                
                Spacer()
                
                // Hien thi % so voi gia hien tai
                if let price = Double(limitPrice), price > 0 {
                    let diff = ((price - currentPrice) / currentPrice) * 100
                    Text("\(diff >= 0 ? "+" : "")\(String(format: "%.1f", diff))%")
                        .font(.caption)
                        .foregroundColor(diff >= 0 ? Color.themeGreen : Color.themeRed)
                }
            }
            
            HStack {
                Text("$")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.themeSecondaryText)
                
                TextField("0.00", text: $limitPrice)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(Color.themeForeground)
                
                // Cac nut dieu chinh nhanh
                HStack(spacing: 8) {
                    Button {
                        if let price = Double(limitPrice) {
                            limitPrice = String(format: "%.2f", price * 0.95)
                        }
                    } label: {
                        Text("-5%")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                            .background(Color.themeRed.opacity(0.2))
                            .foregroundColor(Color.themeRed)
                            .cornerRadius(4)
                    }
                    
                    Button {
                        if let price = Double(limitPrice) {
                            limitPrice = String(format: "%.2f", price * 1.05)
                        }
                    } label: {
                        Text("+5%")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                            .background(Color.themeGreen.opacity(0.2))
                            .foregroundColor(Color.themeGreen)
                            .cornerRadius(4)
                    }
                }
            }
            .padding()
            .background(Color.themeTertiaryBackground)
            .cornerRadius(12)
            
            // Tham chieu gia hien tai
            HStack {
                Text("Gia hien tai:")
                    .font(.caption2)
                    .foregroundColor(Color.themeSecondaryText)
                Text(String(format: "$%.2f", currentPrice))
                    .font(.caption2)
                    .foregroundColor(Color.themeAccent)
            }
        }
    }
    
    // MARK: - Header Coin voi bieu do
    var coinHeader: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: crypto.iconName)
                    .font(.system(size: 40))
                    .foregroundColor(Color.themeAccent)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(crypto.name)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color.themeForeground)
                    
                    Text(crypto.symbol)
                        .font(.caption)
                        .foregroundColor(Color.themeSecondaryText)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(formatPrice(currentPrice))
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color.themeForeground)
                    
                    if let livePrice = marketVM.getCrypto(by: crypto.id) {
                        HStack(spacing: 2) {
                            Image(systemName: livePrice.isPriceUp ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                                .font(.caption2)
                            Text(String(format: "%.2f%%", abs(livePrice.priceChangePercent)))
                        }
                        .foregroundColor(livePrice.isPriceUp ? Color.themeNeonGreen : Color.themeNeonRed)
                        .font(.caption)
                    }
                }
            }
            
            if let livePrice = marketVM.getCrypto(by: crypto.id) {
                PriceChartView(
                    priceHistory: livePrice.priceHistory,
                    isPositive: livePrice.isPriceUp
                )
                .frame(height: 120)
            }
        }
        .padding()
        .background(Color.themeSecondaryBackground)
        .cornerRadius(16)
    }
    
    // MARK: - Chuyen doi Mua/Ban
    var tradeToggle: some View {
        HStack(spacing: 0) {
            Button {
                withAnimation { isBuying = true }
            } label: {
                Text("MUA")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(isBuying ? Color.themeGreen : Color.clear)
                    .foregroundColor(isBuying ? .white : Color.themeSecondaryText)
            }
            
            Button {
                withAnimation { isBuying = false }
            } label: {
                Text("BAN")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(!isBuying ? Color.themeRed : Color.clear)
                    .foregroundColor(!isBuying ? .white : Color.themeSecondaryText)
            }
        }
        .background(Color.themeSecondaryBackground)
        .cornerRadius(12)
    }
    
    // MARK: - Nhap So luong
    var quantityInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("So Luong \(crypto.symbol)")
                .font(.caption)
                .foregroundColor(Color.themeSecondaryText)
            
            HStack {
                TextField("0.00", text: $quantity)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color.themeForeground)
                
                Text(crypto.symbol)
                    .font(.caption)
                    .foregroundColor(Color.themeSecondaryText)
            }
            .padding()
            .background(Color.themeTertiaryBackground)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Thanh truot
    var sliderInput: some View {
        VStack(spacing: 8) {
            Slider(value: $sliderValue, in: 0...1, step: 0.01)
                .accentColor(isBuying ? Color.themeGreen : Color.themeRed)
            
            HStack(spacing: 8) {
                ForEach([0.25, 0.5, 0.75, 1.0], id: \.self) { percent in
                    Button {
                        sliderValue = percent
                    } label: {
                        Text("\(Int(percent * 100))%")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(
                                sliderValue == percent
                                    ? (isBuying ? Color.themeGreen : Color.themeRed)
                                    : Color.themeSecondaryBackground
                            )
                            .foregroundColor(
                                sliderValue == percent ? .white : Color.themeForeground
                            )
                            .cornerRadius(6)
                    }
                }
            }
        }
    }
    
    // MARK: - Thong tin Giao dich
    var tradeInfo: some View {
        VStack(spacing: 12) {
            // Loai lenh
            if orderType == .limit {
                HStack {
                    Text("Loai Lenh")
                        .foregroundColor(Color.themeSecondaryText)
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .font(.caption)
                        Text("Lenh Cho")
                    }
                    .foregroundColor(Color.themeAccent)
                }
            }
            
            HStack {
                Text("Tong Tien Uoc Tinh")
                    .foregroundColor(Color.themeSecondaryText)
                Spacer()
                Text(String(format: "$%.2f", totalValue))
                    .fontWeight(.bold)
                    .foregroundColor(Color.themeForeground)
            }
            
            Divider()
                .background(Color.themeSecondaryText.opacity(0.2))
            
            if isBuying {
                HStack {
                    Text("So Du Kha Dung")
                        .foregroundColor(Color.themeSecondaryText)
                    Spacer()
                    Text(String(format: "$%.2f", balance))
                        .foregroundColor(totalValue > balance ? Color.themeRed : Color.themeForeground)
                }
            } else {
                HStack {
                    Text("Dang Nam Giu")
                        .foregroundColor(Color.themeSecondaryText)
                    Spacer()
                    Text("\(formatQuantity(holdingQuantity)) \(crypto.symbol)")
                        .foregroundColor((Double(quantity) ?? 0) > holdingQuantity ? Color.themeRed : Color.themeForeground)
                }
            }
        }
        .font(.subheadline)
        .padding()
        .background(Color.themeSecondaryBackground.opacity(0.5))
        .cornerRadius(12)
    }
    
    // MARK: - Nut Xac nhan
    var confirmButton: some View {
        Button {
            showConfirmation = true
        } label: {
            HStack {
                if portfolioVM.isLoading {
                    ProgressView()
                    .tint(.white)
                } else {
                    if orderType == .limit {
                        Image(systemName: "clock.fill")
                        Text("Dat Lenh Cho")
                            .fontWeight(.bold)
                    } else {
                        Text(isBuying ? "Tiep Tuc Mua" : "Tiep Tuc Ban")
                            .fontWeight(.bold)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(canTrade ? (isBuying ? Color.themeGreen : Color.themeRed) : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(14)
        }
        .disabled(!canTrade || portfolioVM.isLoading)
    }
    
    // MARK: - Cap nhat so luong tu thanh truot
    func updateQuantityFromSlider() {
        let amount = maxQuantity * sliderValue
        if amount > 0 {
            quantity = formatQuantity(amount)
        } else {
            quantity = ""
        }
    }
    
    // MARK: - Thuc hien Giao dich (Lenh Thi Truong)
    func executeTrade() {
        guard let qty = Double(quantity), qty > 0 else { return }
        guard let liveCrypto = marketVM.getCrypto(by: crypto.id) else { return }
        
        let buyingMode = isBuying
        
        Task { @MainActor in
            let result: Bool
            if buyingMode {
                result = await portfolioVM.buy(crypto: liveCrypto, quantity: qty, authVM: authVM)
            } else {
                result = await portfolioVM.sell(crypto: liveCrypto, quantity: qty, authVM: authVM)
            }
            
            if result {
                alertMessage = portfolioVM.successMessage ?? "Giao dich thanh cong!"
                isSuccess = true
            } else {
                alertMessage = portfolioVM.errorMessage ?? "Co loi xay ra!"
                isSuccess = false
            }
            showAlert = true
        }
    }
    
    // MARK: - Tao Lenh Cho
    func createLimitOrder() {
        guard let qty = Double(quantity), qty > 0 else { return }
        guard let price = Double(limitPrice), price > 0 else { return }
        guard let userId = authVM.currentUser?.id else { return }
        guard let liveCrypto = marketVM.getCrypto(by: crypto.id) else { return }
        
        var success: Bool
        if isBuying {
            success = limitOrderVM.createBuyOrder(
                userId: userId,
                crypto: liveCrypto,
                quantity: qty,
                targetPrice: price
            )
        } else {
            success = limitOrderVM.createSellOrder(
                userId: userId,
                crypto: liveCrypto,
                quantity: qty,
                targetPrice: price
            )
        }
        
        if success {
            alertMessage = limitOrderVM.successMessage ?? "Da dat lenh cho thanh cong!"
            isSuccess = true
        } else {
            alertMessage = limitOrderVM.errorMessage ?? "Khong the dat lenh cho!"
            isSuccess = false
        }
        
        // Doi de dong sheet truoc khi hien thi thong bao
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.showAlert = true
        }
    }
    
    // Dinh dang gia
    func formatPrice(_ price: Double) -> String {
        if price >= 1 {
            return String(format: "$%.2f", price)
        } else if price >= 0.0001 {
            return String(format: "$%.4f", price)
        } else {
            return String(format: "$%.8f", price)
        }
    }
    
    // Dinh dang so luong
    func formatQuantity(_ qty: Double) -> String {
        if qty >= 1 {
            return String(format: "%.4f", qty)
        } else {
            return String(format: "%.6f", qty)
        }
    }
}

struct TradeView_Previews: PreviewProvider {
    static var previews: some View {
        TradeView(crypto: Cryptocurrency.defaultCoins[0])
            .environmentObject(MarketViewModel())
            .environmentObject(PortfolioViewModel())
            .environmentObject(AuthViewModel())
            .environmentObject(LimitOrderViewModel())
    }
}
