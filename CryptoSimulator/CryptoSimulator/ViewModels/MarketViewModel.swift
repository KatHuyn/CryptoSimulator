//
//  MarketViewModel.swift
//  CryptoSimulator
//
//  Quan ly danh sach crypto va cap nhat gia thoi gian thuc tu Binance WebSocket
//

import Foundation
import FirebaseFirestore

// MARK: - Enum Cam Xuc Tin Tuc
enum NewsSentiment: String, Codable {
    case positive = "Tich cuc"
    case negative = "Tieu cuc"
    case neutral = "Trung lap"
}

class MarketViewModel: ObservableObject {
    @Published var cryptocurrencies: [Cryptocurrency] = []
    @Published var isUpdating = false
    @Published var lastAPIUpdate: Date?
    @Published var apiError: String?
    @Published var isWebSocketConnected = false
    
    private let maxHistoryPoints = 30 // Max chart points
    private let webSocketService = BinanceWebSocketService.shared
    private let apiService = CryptoAPIService.shared // Du phong
    
    // Anh xa bieu tuong Binance -> App ID
    private let symbolToAppId: [String: String] = [
        "btcusdt": "btc",
        "ethusdt": "eth",
        "bnbusdt": "bnb",
        "xrpusdt": "xrp",
        "dogeusdt": "doge",
        "solusdt": "sol",
        "adausdt": "ada",
        "avaxusdt": "avax",
        "dotusdt": "dot",
        "polusdt": "matic",
        "shibusdt": "shib",
        "ltcusdt": "ltc",
        "linkusdt": "link",
        "atomusdt": "atom",
        "uniusdt": "uni"
    ]
    
    init() {
        loadDefaultCoins()
        loadDefaultNews()
        
        // Ket noi Binance WebSocket
        webSocketService.delegate = self
        webSocketService.connect()
    }
    
    deinit {
        webSocketService.disconnect()
    }
    
    // MARK: - Tai coin mac dinh
    func loadDefaultCoins() {
        var coins = Cryptocurrency.defaultCoins
        // Khoi tao lich su gia
        for index in coins.indices {
            coins[index].priceHistory = [coins[index].currentPrice]
        }
        cryptocurrencies = coins
    }
    
    // MARK: - Lay gia tu CoinGecko API (du phong khi WebSocket khong kha dung)
    @MainActor
    func fetchRealPrices() async {
        isUpdating = true
        apiError = nil
        
        print("Fetching prices from CoinGecko (fallback)...")
        
        do {
            let coinIds = cryptocurrencies.map { $0.id }
            let pricesData = try await apiService.fetchPricesWithChange(coinIds: coinIds)
            
            print("Received \(pricesData.count) prices from API")
            
            for index in cryptocurrencies.indices {
                let coinId = cryptocurrencies[index].id
                if let data = pricesData[coinId] {
                    cryptocurrencies[index].previousPrice = cryptocurrencies[index].currentPrice
                    cryptocurrencies[index].currentPrice = data.currentPrice
                    cryptocurrencies[index].priceChange24h = data.priceChange24h
                    
                    cryptocurrencies[index].priceHistory.append(data.currentPrice)
                    if cryptocurrencies[index].priceHistory.count > maxHistoryPoints {
                        cryptocurrencies[index].priceHistory.removeFirst()
                    }
                }
            }
            
            lastAPIUpdate = Date()
            
        } catch {
            apiError = "API Error: \(error.localizedDescription)"
            print("API Error: \(error)")
        }
        
        isUpdating = false
    }
    
    // MARK: - Connect WebSocket
    func connectWebSocket() {
        webSocketService.delegate = self
        webSocketService.connect()
    }
    
    // MARK: - Disconnect WebSocket
    func disconnectWebSocket() {
        webSocketService.disconnect()
    }
    
    // MARK: - Get price for a coin
    func getPrice(for cryptoId: String) -> Double {
        return cryptocurrencies.first { $0.id == cryptoId }?.currentPrice ?? 0
    }
    
    // MARK: - Get crypto by ID
    func getCrypto(by id: String) -> Cryptocurrency? {
        return cryptocurrencies.first { $0.id == id }
    }
    
    // MARK: - News - Default news
    @Published var marketNews: [MarketNews] = []
    
    // MARK: - Tai tin tuc mac dinh
    func loadDefaultNews() {
        let defaultNews = [
            MarketNews(
                id: "1",
                title: "Bitcoin vuot moc $45,000, nha dau tu ky vong xu huong tang tiep tuc",
                source: "CoinTelegraph",
                timestamp: Date().addingTimeInterval(-3600), // 1 hour ago
                imageUrl: "newspaper",
                sentiment: .positive
            ),
            MarketNews(
                id: "2",
                title: "Ethereum 2.0 hoan tat nang cap Dencun, giam phi gas dang ke",
                source: "Bloomberg Crypto",
                timestamp: Date().addingTimeInterval(-7200), // 2 hours ago
                imageUrl: "newspaper",
                sentiment: .positive
            ),
            MarketNews(
                id: "3",
                title: "SEC tiep tuc xem xet ho so ETF Ethereum Spot",
                source: "Reuters",
                timestamp: Date().addingTimeInterval(-10800), // 3 hours ago
                imageUrl: "newspaper",
                sentiment: .neutral
            ),
            MarketNews(
                id: "4",
                title: "Solana ghi nhan khoi luong giao dich ky luc trong tuan qua",
                source: "CryptoDaily",
                timestamp: Date().addingTimeInterval(-14400), // 4 hours ago
                imageUrl: "newspaper",
                sentiment: .positive
            ),
            MarketNews(
                id: "5",
                title: "FED giu nguyen lai suat, thi truong crypto phan ung trai chieu",
                source: "VNExpress",
                timestamp: Date().addingTimeInterval(-18000), // 5 hours ago
                imageUrl: "newspaper",
                sentiment: .neutral
            ),
            MarketNews(
                id: "6",
                title: "Cardano ra mat ban cap nhat Hydra, tang toc do xu ly giao dich",
                source: "CoinDesk",
                timestamp: Date().addingTimeInterval(-21600), // 6 hours ago
                imageUrl: "newspaper",
                sentiment: .positive
            ),
            MarketNews(
                id: "7",
                title: "Canh bao: Lua dao crypto gia tang trong mua tang gia",
                source: "Cointelegraph",
                timestamp: Date().addingTimeInterval(-25200), // 7 hours ago
                imageUrl: "newspaper",
                sentiment: .negative
            ),
            MarketNews(
                id: "8",
                title: "BlackRock Bitcoin ETF ghi nhan dong tien vao manh nhat ke tu khi ra mat",
                source: "Bloomberg",
                timestamp: Date().addingTimeInterval(-28800), // 8 hours ago
                imageUrl: "newspaper",
                sentiment: .positive
            )
        ]
        marketNews = defaultNews
    }
    
    // MARK: - Tham chieu Firebase
    private var db: Firestore { Firestore.firestore() }
    
    // MARK: - Logic Yeu thich voi Firebase sync
    func toggleFavorite(for cryptoId: String, userId: String?) {
        if let index = cryptocurrencies.firstIndex(where: { $0.id == cryptoId }) {
            cryptocurrencies[index].isFavorite.toggle()
            // Luu vao Firebase
            if let uid = userId {
                saveFavorites(userId: uid)
            }
        }
    }
    
    // MARK: - Luu yeu thich vao Firebase
    func saveFavorites(userId: String) {
        let favoriteIds = cryptocurrencies.filter { $0.isFavorite }.map { $0.id }
        
        db.collection("users").document(userId).updateData([
            "favorites": favoriteIds
        ]) { error in
            if let error = error {
                // Neu tai lieu chua co truong nay, su dung setData merge
                self.db.collection("users").document(userId).setData([
                    "favorites": favoriteIds
                ], merge: true)
            }
        }
    }
    
    // MARK: - Tai yeu thich tu Firebase
    func loadFavorites(userId: String) async {
        do {
            let doc = try await db.collection("users").document(userId).getDocument()
            if let data = doc.data(), let favoriteIds = data["favorites"] as? [String] {
                // Cap nhat trang thai yeu thich tren luong chinh
                DispatchQueue.main.async {
                    for index in self.cryptocurrencies.indices {
                        self.cryptocurrencies[index].isFavorite = favoriteIds.contains(self.cryptocurrencies[index].id)
                    }
                }
            }
        } catch {
            print("Error loading favorites: \(error)")
        }
    }
    
    // MARK: - Lay danh sach yeu thich
    var favoriteCoins: [Cryptocurrency] {
        cryptocurrencies.filter { $0.isFavorite }
    }
    
    // MARK: - Tang gia nhieu nhat
    var topGainers: [Cryptocurrency] {
        cryptocurrencies.filter { $0.priceChangePercent > 0 }
            .sorted { $0.priceChangePercent > $1.priceChangePercent }
    }
    
    // MARK: - Giam gia nhieu nhat
    var topLosers: [Cryptocurrency] {
        cryptocurrencies.filter { $0.priceChangePercent < 0 }
            .sorted { $0.priceChangePercent < $1.priceChangePercent }
    }
    
    // MARK: - Reset Yeu thich (xoa tat ca yeu thich cuc bo)
    func resetFavorites() {
        for index in cryptocurrencies.indices {
            cryptocurrencies[index].isFavorite = false
        }
    }
    
}

// Model tin tuc voi cam xuc
struct MarketNews: Identifiable {
    let id: String
    let title: String
    let source: String
    let timestamp: Date
    let imageUrl: String
    let sentiment: NewsSentiment
}

// MARK: - Binance WebSocket Delegate
extension MarketViewModel: BinanceWebSocketDelegate {
    func didReceivePriceUpdate(symbol: String, price: Double, change24h: Double) {
        // Tim coin theo bieu tuong Binance
        guard let appId = symbolToAppId[symbol] else { return }
        guard let index = cryptocurrencies.firstIndex(where: { $0.id == appId }) else { return }
        
        // Cap nhat gia
        let oldPrice = cryptocurrencies[index].currentPrice
        
        // Chi cap nhat neu gia thay doi
        if oldPrice != price {
            cryptocurrencies[index].previousPrice = oldPrice
            cryptocurrencies[index].currentPrice = price
            cryptocurrencies[index].priceChange24h = change24h
            
            // Cap nhat lich su gia (gioi han tan suat de tranh qua tai)
            if cryptocurrencies[index].priceHistory.isEmpty ||
               cryptocurrencies[index].priceHistory.last != price {
                cryptocurrencies[index].priceHistory.append(price)
                if cryptocurrencies[index].priceHistory.count > maxHistoryPoints {
                    cryptocurrencies[index].priceHistory.removeFirst()
                }
            }
            
            lastAPIUpdate = Date()
        }
    }
    
    func didDisconnect(error: Error?) {
        isWebSocketConnected = false
        
        if let error = error {
            apiError = "WebSocket disconnected: \(error.localizedDescription)"
            print("WebSocket disconnected: \(error)")
        }
        
        // Chuyen sang CoinGecko API khi WebSocket ngat ket noi
        Task { @MainActor in
            await fetchRealPrices()
        }
    }
}
