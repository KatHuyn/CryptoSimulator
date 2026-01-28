//
//  PriceChartView.swift
//  CryptoSimulator
//
//  Bieu do gia thoi gian thuc
//

import SwiftUI

struct PriceChartView: View {
    let priceHistory: [Double]
    let isPositive: Bool
    
    private var normalizedPrices: [CGFloat] {
        guard let minPrice = priceHistory.min(),
              let maxPrice = priceHistory.max(),
              maxPrice > minPrice else {
            return priceHistory.map { _ in 0.5 }
        }
        
        return priceHistory.map { price in
            CGFloat((price - minPrice) / (maxPrice - minPrice))
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Luoi nen
                VStack(spacing: 0) {
                    ForEach(0..<4, id: \.self) { _ in
                        Divider()
                            .background(Color.gray.opacity(0.2))
                        Spacer()
                    }
                }
                
                // Duong gia
                if priceHistory.count > 1 {
                    Path { path in
                        let width = geometry.size.width
                        let height = geometry.size.height
                        let stepX = width / CGFloat(max(priceHistory.count - 1, 1))
                        
                        for (index, normalizedPrice) in normalizedPrices.enumerated() {
                            let x = CGFloat(index) * stepX
                            let y = height - (normalizedPrice * height * 0.8 + height * 0.1)
                            
                            if index == 0 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(
                        isPositive ? Color.green : Color.red,
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                    )
                    
                    // To mau gradient
                    Path { path in
                        let width = geometry.size.width
                        let height = geometry.size.height
                        let stepX = width / CGFloat(max(priceHistory.count - 1, 1))
                        
                        path.move(to: CGPoint(x: 0, y: height))
                        
                        for (index, normalizedPrice) in normalizedPrices.enumerated() {
                            let x = CGFloat(index) * stepX
                            let y = height - (normalizedPrice * height * 0.8 + height * 0.1)
                            
                            if index == 0 {
                                path.addLine(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                        
                        path.addLine(to: CGPoint(x: geometry.size.width, y: height))
                        path.closeSubpath()
                    }
                    .fill(
                        LinearGradient(
                            colors: [
                                (isPositive ? Color.green : Color.red).opacity(0.3),
                                (isPositive ? Color.green : Color.red).opacity(0.05)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
        }
    }
}

// Bieu do nho cho danh sach
struct MiniChartView: View {
    let priceHistory: [Double]
    let isPositive: Bool
    
    var body: some View {
        PriceChartView(priceHistory: priceHistory, isPositive: isPositive)
            .frame(width: 80, height: 35)
    }
}

struct PriceChartView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            PriceChartView(
                priceHistory: [100, 102, 98, 105, 103, 108, 107, 110, 112, 109],
                isPositive: true
            )
            .frame(height: 150)
            .padding()
            
            MiniChartView(
                priceHistory: [100, 95, 98, 92, 88, 90, 85],
                isPositive: false
            )
            .padding()
        }
    }
}
