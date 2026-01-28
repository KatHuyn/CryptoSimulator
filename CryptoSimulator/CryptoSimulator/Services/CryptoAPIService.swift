//
//  CryptoAPIService.swift
//  CryptoSimulator
//
//  Dich vu lay gia crypto tu CoinGecko API
//

import Foundation

// MARK: - Du lieu Gia voi thong tin thay doi 24h
struct CoinPriceData {
    let currentPrice: Double
    let priceChange24h: Double // % Thay doi 24h
}

// MARK: - Dich vu API Crypto
class CryptoAPIService {
    static let shared = CryptoAPIService()
    
    private let baseURL = "https://api.coingecko.com/api/v3"
    
    // Anh xa tu ID coin trong app sang CoinGecko ID
    private let coinIdMapping: [String: String] = [
        "btc": "bitcoin",
        "eth": "ethereum",
        "bnb": "binancecoin",
        "xrp": "ripple",
        "doge": "dogecoin",
        "sol": "solana",
        "ada": "cardano",
        "avax": "avalanche-2",
        "dot": "polkadot",
        "matic": "polygon-ecosystem-token",
        "shib": "shiba-inu",
        "ltc": "litecoin",
        "link": "chainlink",
        "atom": "cosmos",
        "uni": "uniswap"
    ]
    
    private init() {}
    
    // MARK: - Lay gia va thay doi 24h tu CoinGecko API
    func fetchPricesWithChange(coinIds: [String]) async throws -> [String: CoinPriceData] {
        let geckoIds = coinIds.compactMap { coinIdMapping[$0] }
        let idsString = geckoIds.joined(separator: ",")
        
        // Su dung endpoint voi include_24hr_change=true
        guard let url = URL(string: "\(baseURL)/simple/price?ids=\(idsString)&vs_currencies=usd&include_24hr_change=true") else {
            throw APIError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        var result: [String: CoinPriceData] = [:]
        
        do {
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                for (appId, geckoId) in coinIdMapping {
                    if let coinData = json[geckoId] as? [String: Any],
                       let usdPrice = coinData["usd"] as? Double {
                        let change24h = coinData["usd_24h_change"] as? Double ?? 0.0
                        result[appId] = CoinPriceData(currentPrice: usdPrice, priceChange24h: change24h)
                    }
                }
            }
        } catch {
            print("JSON parsing error: \(error)")
        }
        
        return result
    }
}

// MARK: - Loi API
enum APIError: Error {
    case invalidURL
    case invalidResponse
    
    var localizedDescription: String {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "API connection error"
        }
    }
}
