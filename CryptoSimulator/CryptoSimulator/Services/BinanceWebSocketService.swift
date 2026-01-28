//
//  BinanceWebSocketService.swift
//  CryptoSimulator
//
//  Dich vu nhan gia crypto thoi gian thuc tu Binance WebSocket
//

import Foundation

// MARK: - Phan hoi Binance Ticker
struct BinanceTicker: Codable {
    let symbol: String      // "BTCUSDT"
    let lastPrice: String   // Gia hien tai
    let priceChangePercent: String  // % Thay doi 24h
    
    enum CodingKeys: String, CodingKey {
        case symbol = "s"
        case lastPrice = "c"
        case priceChangePercent = "P"
    }
}

// MARK: - Delegate Cap nhat gia
protocol BinanceWebSocketDelegate: AnyObject {
    func didReceivePriceUpdate(symbol: String, price: Double, change24h: Double)
    func didDisconnect(error: Error?)
}

// MARK: - Dich vu Binance WebSocket
class BinanceWebSocketService: NSObject {
    static let shared = BinanceWebSocketService()
    
    weak var delegate: BinanceWebSocketDelegate?
    
    private var webSocketTask: URLSessionWebSocketTask?
    private var urlSession: URLSession!
    private var isConnected = false
    private var reconnectTimer: Timer?
    private var pingTimer: Timer?
    
    // Anh xa tu ID coin trong app sang ky hieu Binance
    private let symbolMapping: [String: String] = [
        "btc": "BTCUSDT",
        "eth": "ETHUSDT",
        "bnb": "BNBUSDT",
        "xrp": "XRPUSDT",
        "doge": "DOGEUSDT",
        "sol": "SOLUSDT",
        "ada": "ADAUSDT",
        "avax": "AVAXUSDT",
        "dot": "DOTUSDT",
        "matic": "POLUSDT",
        "shib": "SHIBUSDT",
        "ltc": "LTCUSDT",
        "link": "LINKUSDT",
        "atom": "ATOMUSDT",
        "uni": "UNIUSDT"
    ]
    
    // Anh xa nguoc: Ky hieu Binance -> ID App
    private lazy var reverseMapping: [String: String] = {
        var reverse: [String: String] = [:]
        for (appId, binanceSymbol) in symbolMapping {
            reverse[binanceSymbol.lowercased()] = appId
        }
        return reverse
    }()
    
    private override init() {
        super.init()
        let config = URLSessionConfiguration.default
        config.waitsForConnectivity = true
        urlSession = URLSession(configuration: config, delegate: self, delegateQueue: OperationQueue())
    }
    
    // MARK: - Ket noi den Binance WebSocket
    func connect() {
        guard !isConnected else { return }
        
        // Tao URL stream ket hop cho tat ca cac ky hieu
        let streams = symbolMapping.values.map { "\($0.lowercased())@ticker" }.joined(separator: "/")
        let urlString = "wss://stream.binance.com:9443/stream?streams=\(streams)"
        
        guard let url = URL(string: urlString) else {
            print("Invalid WebSocket URL")
            return
        }
        
        print("Connecting to Binance WebSocket...")
        webSocketTask = urlSession.webSocketTask(with: url)
        webSocketTask?.resume()
        isConnected = true
        
        receiveMessage()
        startPingTimer()
    }
    
    // MARK: - Ngat ket noi
    func disconnect() {
        print("Disconnecting WebSocket")
        isConnected = false
        pingTimer?.invalidate()
        pingTimer = nil
        reconnectTimer?.invalidate()
        reconnectTimer = nil
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
    }
    
    // MARK: - Nhan tin nhan
    private func receiveMessage() {
        guard isConnected else { return }
        
        webSocketTask?.receive { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self.handleMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        self.handleMessage(text)
                    }
                @unknown default:
                    break
                }
                
                // Tiep tuc nhan tin nhan
                self.receiveMessage()
                
            case .failure(let error):
                print("WebSocket error: \(error)")
                self.handleDisconnect(error: error)
            }
        }
    }
    
    // MARK: - Xu ly tin nhan den
    private func handleMessage(_ text: String) {
        guard let data = text.data(using: .utf8) else { return }
        
        do {
            // Binance combined stream format: {"stream":"btcusdt@ticker","data":{...}}
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let streamData = json["data"] as? [String: Any] {
                
                if let symbol = streamData["s"] as? String,
                   let priceStr = streamData["c"] as? String,
                   let changeStr = streamData["P"] as? String,
                   let price = Double(priceStr),
                   let change24h = Double(changeStr) {
                    
                    // Goi delegate tren luong chinh
                    DispatchQueue.main.async { [weak self] in
                        self?.delegate?.didReceivePriceUpdate(
                            symbol: symbol.lowercased(),
                            price: price,
                            change24h: change24h
                        )
                    }
                }
            }
        } catch {
            print("JSON parse error: \(error)")
        }
    }
    
    // MARK: - Xu ly ngat ket noi
    private func handleDisconnect(error: Error?) {
        isConnected = false
        pingTimer?.invalidate()
        
        DispatchQueue.main.async { [weak self] in
            self?.delegate?.didDisconnect(error: error)
        }
        
        // Tu dong ket noi lai sau 5 giay
        scheduleReconnect()
    }
    
    // MARK: - Ket noi lai
    private func scheduleReconnect() {
        reconnectTimer?.invalidate()
        reconnectTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { [weak self] _ in
            print("Reconnecting WebSocket...")
            self?.connect()
        }
    }
    
    // MARK: - Timer Ping (Giuy ket noi)
    private func startPingTimer() {
        pingTimer?.invalidate()
        pingTimer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            self?.sendPing()
        }
    }
    
    private func sendPing() {
        webSocketTask?.sendPing { error in
            if let error = error {
                print("Ping failed: \(error)")
            }
        }
    }
    
    // MARK: - Lay App ID tu Ky hieu Binance
    func getAppId(for binanceSymbol: String) -> String? {
        return reverseMapping[binanceSymbol.lowercased()]
    }
    
    // MARK: - Lay Ky hieu Binance tu App ID
    func getBinanceSymbol(for appId: String) -> String? {
        return symbolMapping[appId]
    }
}

// MARK: - URLSessionWebSocketDelegate
extension BinanceWebSocketService: URLSessionWebSocketDelegate {
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        print("WebSocket connected successfully!")
        isConnected = true
    }
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        print("WebSocket closed: \(closeCode)")
        handleDisconnect(error: nil)
    }
}
