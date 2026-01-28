//
//  HoldingRowView.swift
//  CryptoSimulator
//
//  Dong hien thi mot coin dang nam giu
//

import SwiftUI

struct HoldingRowView: View {
    let holding: Holding
    let currentPrice: Double
    var isHidden: Bool = false
    
    var body: some View {
        HStack {
            // Bieu tuong & Thong tin
            HStack(spacing: 12) {
                coinIcon
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(holding.cryptoSymbol)
                        .font(.headline)
                        .foregroundColor(Color.themeForeground)
                    
                    if isHidden {
                        Text("**** coin")
                            .font(.caption)
                            .foregroundColor(Color.themeSecondaryText)
                    } else {
                        Text("\(formatQuantity(holding.quantity)) coin")
                            .font(.caption)
                            .foregroundColor(Color.themeSecondaryText)
                    }
                }
            }
            
            Spacer()
            
            // Gia tri & Loi/Lo
            VStack(alignment: .trailing, spacing: 4) {
                if isHidden {
                    Text("****")
                        .font(.headline)
                        .foregroundColor(Color.themeForeground)
                    
                    Text("****")
                        .font(.caption)
                        .foregroundColor(Color.themeSecondaryText)
                } else {
                    let value = holding.currentValue(at: currentPrice)
                    Text(String(format: "$%.2f", value))
                        .font(.headline)
                        .foregroundColor(Color.themeForeground)
                    
                    let profitLoss = holding.profitLoss(at: currentPrice)
                    let percent = (profitLoss / (holding.averageBuyPrice * holding.quantity)) * 100
                    
                    HStack(spacing: 4) {
                        Image(systemName: profitLoss >= 0 ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                            .font(.caption2)
                        
                        Text(formattedPL(profitLoss: profitLoss, percent: percent))
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(profitLoss >= 0 ? Color.themeNeonGreen : Color.themeNeonRed)
                }
            }
        }
        .padding()
    }
    
    private func formattedPL(profitLoss: Double, percent: Double) -> String {
        let sign = profitLoss >= 0 ? "+" : "-"
        let amountStr = String(format: "$%.2f", abs(profitLoss))
        let percentStr = String(format: "%.1f%%", abs(percent))
        return "\(sign)\(amountStr) (\(percentStr))"
    }
    
    var coinIcon: some View {
        let iconName: String
        let color: Color
        
        switch holding.cryptoId.lowercased() {
        case "btc":
            iconName = "bitcoinsign.circle.fill"
            color = .orange
        case "eth":
            iconName = "e.circle.fill"
            color = .purple
        case "bnb":
            iconName = "b.circle.fill"
            color = .yellow
        case "xrp":
            iconName = "x.circle.fill"
            color = .blue
        case "doge":
            iconName = "d.circle.fill"
            color = .brown
        case "sol":
            iconName = "s.circle.fill"
            color = .cyan
        default:
            iconName = "dollarsign.circle.fill"
            color = .gray
        }
        
        return Image(systemName: iconName)
            .font(.title)
            .foregroundColor(color)
            .frame(width: 44, height: 44)
            .background(color.opacity(0.1))
            .cornerRadius(22)
    }
    
    func formatQuantity(_ qty: Double) -> String {
        if qty >= 1 {
            return String(format: "%.4f", qty)
        } else {
            return String(format: "%.6f", qty)
        }
    }
}

struct HoldingRowView_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            HoldingRowView(
                holding: Holding(
                    cryptoId: "btc",
                    cryptoName: "Bitcoin",
                    cryptoSymbol: "BTC",
                    quantity: 0.5,
                    averageBuyPrice: 40000
                ),
                currentPrice: 45000,
                isHidden: false
            )
            
            HoldingRowView(
                holding: Holding(
                    cryptoId: "btc",
                    cryptoName: "Bitcoin",
                    cryptoSymbol: "BTC",
                    quantity: 0.5,
                    averageBuyPrice: 40000
                ),
                currentPrice: 45000,
                isHidden: true
            )
        }
        .background(Color.themeBackground)
        .preferredColorScheme(.dark)
    }
}
