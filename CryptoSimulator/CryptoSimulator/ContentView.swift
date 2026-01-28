//
//  ContentView.swift
//  CryptoSimulator
//
//  Man hinh chinh - Xac thuc va Dieu huong TabView
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authVM: AuthViewModel
    
    init() {
        UITabBar.appearance().isHidden = true
    }
    
    var body: some View {
        Group {
            if authVM.userSession != nil {
                MainTabView()
                    .preferredColorScheme(.dark)
            } else {
                LoginView()
                    .preferredColorScheme(.dark)
            }
        }
    }
}

// Tab View Chinh
struct MainTabView: View {
    @EnvironmentObject var portfolioVM: PortfolioViewModel
    @EnvironmentObject var limitOrderVM: LimitOrderViewModel
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var authVM: AuthViewModel
    
    @State private var currentTab = "Market"
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Noi dung chinh
            TabView(selection: $currentTab) {
                MarketView()
                    .tag("Market")
                
                PortfolioView()
                    .tag("Portfolio")
                
                NewsView()
                    .tag("News")
                
                TransactionHistoryView()
                    .tag("History")
            }
            
            // Thanh Tab Tuy chinh
            HStack(spacing: 0) {
                TabButton(title: "Thi Truong", image: "chart.bar.fill", selectedTab: $currentTab, tag: "Market")
                
                TabButton(title: "Vi", image: "wallet.pass.fill", selectedTab: $currentTab, tag: "Portfolio")
                
                TabButton(title: "Tin Tuc", image: "newspaper.fill", selectedTab: $currentTab, tag: "News")
                
                // Lich su voi badge
                ZStack(alignment: .topTrailing) {
                    TabButton(title: "Lich Su", image: "clock.arrow.circlepath", selectedTab: $currentTab, tag: "History")
                    
                    // Badge
                    if !limitOrderVM.pendingOrders.isEmpty {
                        Text("\(limitOrderVM.pendingOrders.count)")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(4)
                            .background(Color.themeAccent)
                            .clipShape(Circle())
                            .offset(x: -15, y: 5)
                    }
                }
            }
            .padding(.top)
            .padding(.bottom, 20)
            .background(Color.themeSecondaryBackground)
            .cornerRadius(20)
            .padding(.horizontal)
            .padding(.bottom, 10)
            .shadow(color: Color.black.opacity(0.3), radius: 5, x: 0, y: 5)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onAppear {
            Task {
                await portfolioVM.loadHoldings()
                await portfolioVM.loadTransactions()
                await portfolioVM.loadEquityHistory()
                
                // Tai danh sach yeu thich va lenh cho tu Firebase
                if let userId = authVM.currentUser?.id {
                    await marketVM.loadFavorites(userId: userId)
                    await limitOrderVM.loadLimitOrders(userId: userId)
                    limitOrderVM.startListening(userId: userId)
                }
            }
        }
        .onDisappear {
            // Dung lang nghe khi view an
            limitOrderVM.stopListening()
        }
        // Tai du lieu khi da lay duoc currentUser
        .onChange(of: authVM.currentUser?.id) { newUserId in
            if let userId = newUserId {
                Task {
                    await marketVM.loadFavorites(userId: userId)
                    await limitOrderVM.loadLimitOrders(userId: userId)
                    limitOrderVM.startListening(userId: userId)
                }
            }
        }
        // Kiem tra va khop lenh cho khi gia cap nhat
        .onReceive(marketVM.$isUpdating) { isUpdating in
            if !isUpdating {
                Task {
                    await limitOrderVM.checkAndFillOrders(
                        marketVM: marketVM,
                        portfolioVM: portfolioVM,
                        authVM: authVM
                    )
                }
            }
        }
    }
}

struct TabButton: View {
    var title: String
    var image: String
    @Binding var selectedTab: String
    var tag: String
    
    var body: some View {
        Button {
            withAnimation { selectedTab = tag }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: image)
                    .font(.system(size: 20))
                
                Text(title)
                    .font(.caption2)
            }
            .foregroundColor(selectedTab == tag ? Color.themeAccent : Color.gray)
            .frame(maxWidth: .infinity)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AuthViewModel())
            .environmentObject(MarketViewModel())
            .environmentObject(PortfolioViewModel())
            .environmentObject(LimitOrderViewModel())
    }
}
