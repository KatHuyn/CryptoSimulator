//
//  CryptoSimulatorApp.swift
//  CryptoSimulator
//
//  Ung dung mo phong dau tu crypto
//

import SwiftUI
import FirebaseCore

// AppDelegate de khoi tao Firebase
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct CryptoSimulatorApp: App {
    // Dang ky AppDelegate cho Firebase
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // Cac doi tuong State
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var marketVM = MarketViewModel()
    @StateObject private var portfolioVM = PortfolioViewModel()
    @StateObject private var limitOrderVM = LimitOrderViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authVM)
                .environmentObject(marketVM)
                .environmentObject(portfolioVM)
                .environmentObject(limitOrderVM)
        }
    }
}
