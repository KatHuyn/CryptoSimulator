//
//  ConfirmationSheetView.swift
//  CryptoSimulator
//
//  Bang xac nhan truoc khi thuc hien giao dich
//

import SwiftUI

struct ConfirmationSheetView: View {
    let isBuying: Bool
    let cryptoSymbol: String
    let cryptoName: String
    let quantity: Double
    let price: Double
    let onConfirm: () -> Void
    let onCancel: () -> Void
    
    // Tinh tong
    var totalValue: Double {
        quantity * price
    }
    
    // Phi giao dich (0% cho mo phong)
    let feePercent: Double = 0.0
    
    var body: some View {
        VStack(spacing: 24) {
            // Tieu de
            VStack(spacing: 8) {
                Image(systemName: isBuying ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(isBuying ? Color.themeGreen : Color.themeRed)
                
                Text("Xac Nhan \(isBuying ? "Mua" : "Ban")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.themeForeground)
            }
            
            // Chi tiet giao dich
            VStack(spacing: 16) {
                // Thong tin coin
                HStack {
                    Text("Coin")
                        .foregroundColor(Color.themeSecondaryText)
                    Spacer()
                    Text("\(cryptoName) (\(cryptoSymbol))")
                        .fontWeight(.semibold)
                        .foregroundColor(Color.themeForeground)
                }
                
                Divider()
                    .background(Color.themeSecondaryText.opacity(0.3))
                
                // So luong
                HStack {
                    Text("So Luong")
                        .foregroundColor(Color.themeSecondaryText)
                    Spacer()
                    Text(formatQuantity(quantity))
                        .fontWeight(.semibold)
                        .foregroundColor(Color.themeForeground)
                    Text(cryptoSymbol)
                        .foregroundColor(Color.themeSecondaryText)
                }
                
                // Gia
                HStack {
                    Text("Gia")
                        .foregroundColor(Color.themeSecondaryText)
                    Spacer()
                    Text(formatPrice(price))
                        .fontWeight(.semibold)
                        .foregroundColor(Color.themeForeground)
                }
                
                // Phi
                HStack {
                    Text("Phi Giao Dich")
                        .foregroundColor(Color.themeSecondaryText)
                    Spacer()
                    Text(String(format: "%.1f%%", feePercent))
                        .fontWeight(.semibold)
                        .foregroundColor(Color.themeGreen)
                }
                
                Divider()
                    .background(Color.themeSecondaryText.opacity(0.3))
                
                // Tong
                HStack {
                    Text("Tong Tien")
                        .font(.headline)
                        .foregroundColor(Color.themeForeground)
                    Spacer()
                    Text(String(format: "$%.2f", totalValue))
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(isBuying ? Color.themeRed : Color.themeGreen)
                }
            }
            .padding()
            .background(Color.themeSecondaryBackground)
            .cornerRadius(16)
            
            // Canh bao
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(Color.themeAccent)
                Text("Lenh se duoc khop ngay lap tuc theo gia hien tai")
                    .font(.caption)
                    .foregroundColor(Color.themeSecondaryText)
            }
            .padding()
            .background(Color.themeAccent.opacity(0.1))
            .cornerRadius(12)
            
            Spacer()
            
            // Cac nut
            VStack(spacing: 12) {
                // Nut Xac nhan
                Button {
                    onConfirm()
                } label: {
                    HStack {
                        Image(systemName: isBuying ? "checkmark.circle.fill" : "arrow.up.circle.fill")
                        Text("Xac Nhan \(isBuying ? "Mua" : "Ban")")
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isBuying ? Color.themeGreen : Color.themeRed)
                    .foregroundColor(.white)
                    .cornerRadius(14)
                }
                
                // Nut Huy
                Button {
                    onCancel()
                } label: {
                    Text("Huy")
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.themeSecondaryBackground)
                        .foregroundColor(Color.themeForeground)
                        .cornerRadius(14)
                }
            }
        }
        .padding(24)
        .background(Color.themeBackground)
    }
    
    // Dinh dang gia
    func formatPrice(_ price: Double) -> String {
        if price >= 1 {
            return String(format: "$%.2f", price)
        } else if price >= 0.0001 {
            return String(format: "$%.4f", price)
        } else {
            return String(format: "$%.8f", price)
        }
    }
    
    // Dinh dang so luong
    func formatQuantity(_ qty: Double) -> String {
        if qty >= 1 {
            return String(format: "%.4f", qty)
        } else {
            return String(format: "%.6f", qty)
        }
    }
}

struct ConfirmationSheetView_Previews: PreviewProvider {
    static var previews: some View {
        ConfirmationSheetView(
            isBuying: true,
            cryptoSymbol: "BTC",
            cryptoName: "Bitcoin",
            quantity: 0.05,
            price: 45000,
            onConfirm: {},
            onCancel: {}
        )
        .preferredColorScheme(.dark)
    }
}
