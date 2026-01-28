//
//  CryptoRowView.swift
//  CryptoSimulator
//
//  Dong hien thi mot dong crypto
//

import SwiftUI

struct CryptoRowView: View {
    let crypto: Cryptocurrency
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @State private var isFlashing = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Nut Yeu Thich
            Button {
                withAnimation {
                    marketVM.toggleFavorite(for: crypto.id, userId: authVM.currentUser?.id)
                }
            } label: {
                Image(systemName: crypto.isFavorite ? "star.fill" : "star")
                    .foregroundColor(crypto.isFavorite ? Color.themeAccent : Color.themeSecondaryText)
                    .font(.system(size: 16))
            }
            .buttonStyle(.plain)
            
            // Bieu tuong
            Image(systemName: crypto.iconName)
                .font(.title2)
                .foregroundColor(Color.themeAccent)
                .frame(width: 40, height: 40)
                .background(Color.themeSecondaryBackground)
                .cornerRadius(20)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
            
            // Ten va Ky hieu
            VStack(alignment: .leading, spacing: 4) {
                Text(crypto.symbol)
                    .font(.headline)
                    .foregroundColor(Color.themeForeground)
                
                Text(crypto.name)
                    .font(.caption)
                    .foregroundColor(Color.themeSecondaryText)
            }
            
            Spacer()
            
            // Bieu do mini (Sparkline)
            MiniChartView(
                priceHistory: crypto.priceHistory,
                isPositive: crypto.isPriceUp
            )
            .frame(width: 60, height: 30)
            .padding(.trailing, 8)
            
            // Gia va % thay doi
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatPrice(crypto.currentPrice))
                    .font(.system(.subheadline, design: .monospaced))
                    .fontWeight(.semibold)
                    .foregroundColor(Color.themeForeground)
                    .scaleEffect(isFlashing ? 1.05 : 1.0)
                
                HStack(spacing: 4) {
                    Image(systemName: crypto.isPriceUp ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                        .font(.caption2)
                    
                    Text(String(format: "%.2f%%", abs(crypto.priceChangePercent)))
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(crypto.isPriceUp ? Color.themeGreen.opacity(0.2) : Color.themeRed.opacity(0.2))
                )
                .foregroundColor(crypto.isPriceUp ? Color.themeGreen : Color.themeRed)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color.themeSecondaryBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(crypto.isPriceUp ? Color.themeGreen : Color.themeRed, lineWidth: isFlashing ? 1 : 0)
                .opacity(isFlashing ? 0.5 : 0)
        )
        .onChange(of: crypto.currentPrice) { _ in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isFlashing = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation {
                    isFlashing = false
                }
            }
        }
    }
    
    // Mau icon theo coin
    var iconColor: Color {
        switch crypto.id {
        case "btc": return .orange
        case "eth": return .purple
        case "bnb": return .yellow
        case "xrp": return .blue
        case "doge": return .brown
        case "sol": return .cyan
        default: return .gray
        }
    }
    
    // Format gia theo do lon
    func formatPrice(_ price: Double) -> String {
        if price >= 1 {
            return String(format: "$%.2f", price)
        } else if price >= 0.0001 {
            return String(format: "$%.4f", price)
        } else {
            return String(format: "$%.8f", price)
        }
    }
}

struct CryptoRowView_Previews: PreviewProvider {
    static var previews: some View {
        CryptoRowView(crypto: Cryptocurrency.defaultCoins[0])
            .environmentObject(MarketViewModel())
            .environmentObject(AuthViewModel())
    }
}
