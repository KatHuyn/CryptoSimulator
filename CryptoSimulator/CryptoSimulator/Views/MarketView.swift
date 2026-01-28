//
//  MarketView.swift
//  CryptoSimulator
//
//  Man hinh thi truong - danh sach gia crypto
//

import SwiftUI

// MARK: - Enum Danh muc Thi truong
enum MarketCategory: String, CaseIterable {
    case all = "Tat Ca"
    case gainers = "Tang"
    case losers = "Giam"
    case watchlist = "Yeu Thich"
}

struct MarketView: View {
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var portfolioVM: PortfolioViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var limitOrderVM: LimitOrderViewModel
    
    @State private var selectedCrypto: Cryptocurrency?
    @State private var showTradeView = false
    @State private var selectedCategory: MarketCategory = .all
    
    // Lay coin theo danh muc
    var displayCoins: [Cryptocurrency] {
        switch selectedCategory {
        case .all:
            return marketVM.cryptocurrencies
        case .gainers:
            return marketVM.topGainers
        case .losers:
            return marketVM.topLosers
        case .watchlist:
            return marketVM.favoriteCoins
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Nen
                Color.themeBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header Cam xuc Thi truong
                    marketSentimentHeader
                        .padding(.bottom, 12)
                    
                    // Cac tab Danh muc
                    categoryTabs
                        .padding(.horizontal)
                        .padding(.bottom, 12)
                    
                    // Danh sach coin
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            if displayCoins.isEmpty {
                                emptyStateView
                            } else {
                                ForEach(displayCoins) { crypto in
                                    CryptoRowView(crypto: crypto)
                                        .onTapGesture {
                                            selectedCrypto = crypto
                                            showTradeView = true
                                        }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 80)
                    }
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .sheet(isPresented: $showTradeView) {
                if let crypto = selectedCrypto {
                    TradeView(crypto: crypto)
                        .environmentObject(marketVM)
                        .environmentObject(portfolioVM)
                        .environmentObject(authVM)
                        .environmentObject(limitOrderVM)
                }
            }
        }
    }
    
    // MARK: - Cac tab Danh muc
    var categoryTabs: some View {
        HStack(spacing: 8) {
            ForEach(MarketCategory.allCases, id: \.self) { category in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedCategory = category
                    }
                } label: {
                    HStack(spacing: 4) {
                        if category == .gainers {
                            Image(systemName: "arrow.up")
                                .font(.caption2)
                        } else if category == .losers {
                            Image(systemName: "arrow.down")
                                .font(.caption2)
                        } else if category == .watchlist {
                            Image(systemName: "star.fill")
                                .font(.caption2)
                        }
                        
                        Text(category.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        selectedCategory == category
                            ? categoryColor(category)
                            : Color.themeSecondaryBackground
                    )
                    .foregroundColor(
                        selectedCategory == category
                            ? (category == .all ? .black : .white)
                            : Color.themeSecondaryText
                    )
                    .cornerRadius(20)
                }
            }
        }
    }
    
    // Mau danh muc
    func categoryColor(_ category: MarketCategory) -> Color {
        switch category {
        case .all: return Color.themeAccent
        case .gainers: return Color.themeGreen
        case .losers: return Color.themeRed
        case .watchlist: return Color.purple
        }
    }
    
    // MARK: - Trang thai Trong
    var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: emptyStateIcon)
                .font(.system(size: 40))
                .foregroundColor(Color.themeSecondaryText)
            
            Text(emptyStateMessage)
                .font(.subheadline)
                .foregroundColor(Color.themeSecondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }
    
    var emptyStateIcon: String {
        switch selectedCategory {
        case .gainers: return "arrow.up.right"
        case .losers: return "arrow.down.right"
        case .watchlist: return "star"
        default: return "tray"
        }
    }
    
    var emptyStateMessage: String {
        switch selectedCategory {
        case .gainers: return "Chua co coin nao tang gia"
        case .losers: return "Chua co coin nao giam gia"
        case .watchlist: return "Chua co coin yeu thich\nNhan giu vao coin de them vao danh sach"
        default: return "Khong co du lieu"
        }
    }
    
    // MARK: - Header
    var marketSentimentHeader: some View {
        VStack(spacing: 16) {
            // Thanh tren: Avatar & So du
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Xin chao, Trader")
                        .font(.caption)
                        .foregroundColor(Color.themeSecondaryText)
                    Text("So Du Tai Khoan")
                        .font(.headline)
                        .foregroundColor(Color.themeForeground)
                }
                
                Spacer()
            }
            
            // Tong so du lon
            HStack {
                let totalBalance = (authVM.currentUser?.balance ?? 0)
                Text(String(format: "$%.2f", totalBalance))
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color.themeForeground)
                
                Spacer()
                
                // Chi bao trang thai API
                HStack(spacing: 4) {
                    Circle()
                    .fill(marketVM.isUpdating ? Color.orange : Color.blue)
                    .frame(width: 6, height: 6)
                    Text(marketVM.isUpdating ? "DANG CAP NHAT..." : "COINGECKO")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(marketVM.isUpdating ? Color.orange : Color.blue)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background((marketVM.isUpdating ? Color.orange : Color.blue).opacity(0.1))
                .cornerRadius(10)
            }
        }
        .padding()
        .background(Color.themeBackground)
    }
}

struct MarketView_Previews: PreviewProvider {
    static var previews: some View {
        MarketView()
            .environmentObject(MarketViewModel())
            .environmentObject(PortfolioViewModel())
            .environmentObject(AuthViewModel())
            .environmentObject(LimitOrderViewModel())
    }
}
