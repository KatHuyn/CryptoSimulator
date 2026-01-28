//
//  PortfolioView.swift
//  CryptoSimulator
//
//  Man hinh danh muc - tai san va Loi/Lo voi chuc nang An So Du va Bieu do Tai san
//

import SwiftUI

struct PortfolioView: View {
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var portfolioVM: PortfolioViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var limitOrderVM: LimitOrderViewModel
    
    @State private var showResetAlert = false
    @State private var isBalanceHidden = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.themeBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // The Tong quan Danh muc
                        portfolioSummaryCard
                        
                        // Bieu do Tai san
                        EquityCurveView(equityHistory: portfolioVM.equityHistory)
                        
                        // Bieu do Phan bo (Allocation)
                        if !portfolioVM.holdings.isEmpty {
                            AllocationPieChart(holdings: portfolioVM.holdings, marketVM: marketVM)
                                .frame(height: 220)
                                .padding()
                                .background(Color.themeSecondaryBackground)
                                .cornerRadius(16)
                        }
                        
                        // Danh sach Tai san
                        holdingsSection
                    }
                    .padding()
                    .padding(.bottom, 80)
                }
            }
            .navigationTitle("Vi Cua Toi")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor.white]
                UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.white]
                
                // Khoi tao lich su tai san neu trong
                portfolioVM.initializeEquityHistory(initialBalance: authVM.currentUser?.balance ?? 10000)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showResetAlert = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(Color.themeSecondaryText)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        // Nut An So Du
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isBalanceHidden.toggle()
                            }
                        } label: {
                            Image(systemName: isBalanceHidden ? "eye.slash.fill" : "eye.fill")
                                .foregroundColor(Color.themeSecondaryText)
                        }
                        
                        // Lam moi
                        Button {
                            Task {
                                await portfolioVM.loadHoldings()
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .foregroundColor(Color.themeAccent)
                        }
                    }
                }
            }
            .alert("Khoi phuc cai dat goc?", isPresented: $showResetAlert) {
                Button("Huy", role: .cancel) { }
                Button("Reset Hoan Toan", role: .destructive) {
                    Task {
                        // 1. Reset Firebase
                        await authVM.resetAccountCompletely()
                        
                        // 2. Reset trang thai Portfolio cuc bo
                        portfolioVM.resetPortfolio()
                        
                        // 3. Reset trang thai LimitOrders cuc bo
                        limitOrderVM.resetLocalOrders()
                        
                        // 4. Reset trang thai Yeu thich cuc bo
                        marketVM.resetFavorites()
                        
                        // 5. Tai lai tu Firebase
                        await portfolioVM.loadHoldings()
                        await portfolioVM.loadTransactions()
                        await portfolioVM.loadEquityHistory()
                    }
                }
            } message: {
                Text("Toan bo tai san, giao dich, lenh cho va danh sach yeu thich se bi xoa. So du se quay ve $10,000.")
            }
            .onAppear {
                Task {
                    await portfolioVM.loadHoldings()
                }
            }
        }
    }
    
    // MARK: - The Tong quan Danh muc
    var portfolioSummaryCard: some View {
        VStack(spacing: 20) {
            // Tong gia tri
            VStack(spacing: 8) {
                HStack {
                    Text("Tong Gia Tri Danh Muc")
                        .font(.subheadline)
                        .foregroundColor(Color.themeSecondaryText)
                    
                    Spacer()
                }
                
                let totalValue = portfolioVM.totalPortfolioValue(marketVM: marketVM) + (authVM.currentUser?.balance ?? 0)
                
                HStack {
                    if isBalanceHidden {
                        Text("******")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(Color.themeForeground)
                    } else {
                        Text(String(format: "$%.2f", totalValue))
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(Color.themeForeground)
                    }
                    
                    Spacer()
                }
            }
            
            Divider()
                .background(Color.themeSecondaryText.opacity(0.3))
            
            // Chi tiet
            HStack(spacing: 0) {
                // So du
                VStack(spacing: 4) {
                    Text("Tien Mat")
                        .font(.caption)
                        .foregroundColor(Color.themeSecondaryText)
                    
                    if isBalanceHidden {
                        Text("****")
                            .font(.headline)
                            .foregroundColor(Color.themeAccent)
                    } else {
                        Text(String(format: "$%.2f", authVM.currentUser?.balance ?? 0))
                            .font(.headline)
                            .foregroundColor(Color.themeAccent)
                    }
                }
                .frame(maxWidth: .infinity)
                
                Divider()
                    .frame(height: 30)
                
                // Loi/Lo
                VStack(spacing: 4) {
                    Text("Tong Loi/Lo")
                        .font(.caption)
                        .foregroundColor(Color.themeSecondaryText)
                    
                    let pl = portfolioVM.totalProfitLoss(marketVM: marketVM)
                    
                    if isBalanceHidden {
                        Text("****")
                            .font(.headline)
                            .foregroundColor(Color.themeSecondaryText)
                    } else {
                        let sign = pl >= 0 ? "+" : "-"
                        let plString = String(format: "$%.2f", abs(pl))
                        
                        Text("\(sign)\(plString)")
                            .font(.headline)
                            .foregroundColor(pl >= 0 ? Color.themeNeonGreen : Color.themeNeonRed)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(20)
        .background(Color.themeSecondaryBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Phan Danh muc Tai san
    var holdingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Dang Nam Giu")
                .font(.headline)
                .foregroundColor(Color.themeForeground)
                .padding(.horizontal, 4)
            
            if portfolioVM.holdings.isEmpty {
                // Trang thai trong
                VStack(spacing: 16) {
                    Image(systemName: "tray")
                        .font(.system(size: 50))
                        .foregroundColor(Color.themeSecondaryText)
                    
                    Text("Ban chua so huu coin nao")
                        .font(.subheadline)
                        .foregroundColor(Color.themeSecondaryText)
                    
                    Text("Hay sang tab Thi Truong de mua ngay!")
                        .font(.caption)
                        .padding(8)
                        .background(Color.themeAccent.opacity(0.1))
                        .cornerRadius(8)
                        .foregroundColor(Color.themeAccent)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(Color.themeSecondaryBackground)
                .cornerRadius(16)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(portfolioVM.holdings) { holding in
                        let price = marketVM.getPrice(for: holding.cryptoId)
                        HoldingRowView(holding: holding, currentPrice: price, isHidden: isBalanceHidden)
                            .background(Color.themeSecondaryBackground)
                            .cornerRadius(12)
                    }
                }
            }
        }
    }
}

// MARK: - Thanh phan Bieu do Tron
struct AllocationPieChart: View {
    let holdings: [Holding]
    let marketVM: MarketViewModel
    
    var body: some View {
        HStack {
            // Bieu do
            ZStack {
                ForEach(slices.indices, id: \.self) { index in
                    let slice = slices[index]
                    PieSliceView(startAngle: slice.startAngle, endAngle: slice.endAngle)
                        .fill(getColor(for: index))
                }
                
                // Lo (trung tam)
                Circle()
                    .fill(Color.themeSecondaryBackground)
                    .frame(width: 80, height: 80)
            }
            .frame(width: 140, height: 140)
            
            Spacer()
            
            // Chu thich
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(slices.prefix(5).enumerated()), id: \.element.id) { index, slice in
                    HStack {
                        Circle()
                            .fill(getColor(for: index))
                            .frame(width: 8, height: 8)
                        Text(slice.label)
                            .font(.caption)
                            .foregroundColor(Color.themeForeground)
                        Spacer()
                        Text(String(format: "%.1f%%", slice.percent * 100))
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(Color.themeSecondaryText)
                    }
                }
            }
            .frame(width: 120)
        }
    }
    
    struct Slice: Identifiable {
        let id = UUID()
        var startAngle: Angle
        var endAngle: Angle
        var percent: Double
        var label: String
    }
    
    var slices: [Slice] {
        let total = holdings.reduce(0) { $0 + $1.currentValue(at: marketVM.getPrice(for: $1.cryptoId)) }
        guard total > 0 else { return [] }
        
        var currentAngle = Angle(degrees: 0)
        var result: [Slice] = []
        
        for holding in holdings {
            let value = holding.currentValue(at: marketVM.getPrice(for: holding.cryptoId))
            let percent = value / total
            let angle = Angle(degrees: percent * 360)
            
            result.append(Slice(
                startAngle: currentAngle,
                endAngle: currentAngle + angle,
                percent: percent,
                label: holding.cryptoSymbol
            ))
            
            currentAngle += angle
        }
        return result.sorted { $0.percent > $1.percent }
    }
    
    func getColor(for index: Int) -> Color {
        let colors: [Color] = [.themeAccent, .blue, .purple, .pink, .orange, .cyan]
        return colors[index % colors.count]
    }
}

struct PieSliceView: Shape {
    var startAngle: Angle
    var endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        path.move(to: center)
        path.addArc(center: center, radius: rect.width / 2, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.closeSubpath()
        return path
    }
}

struct PortfolioView_Previews: PreviewProvider {
    static var previews: some View {
        PortfolioView()
            .environmentObject(MarketViewModel())
            .environmentObject(PortfolioViewModel())
            .environmentObject(AuthViewModel())
            .environmentObject(LimitOrderViewModel())
    }
}
