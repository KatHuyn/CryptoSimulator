//
//  EquityCurveView.swift
//  CryptoSimulator
//
//  Bieu do hien thi bien dong tong tai san
//

import SwiftUI

struct EquityCurveView: View {
    let equityHistory: [Double]
    let days: Int = 7
    
    // Tinh xu huong
    var isPositive: Bool {
        guard let first = equityHistory.first, let last = equityHistory.last else {
            return true
        }
        return last >= first
    }
    
    // Tinh % thay doi
    var changePercent: Double {
        guard let first = equityHistory.first, let last = equityHistory.last, first > 0 else {
            return 0
        }
        return ((last - first) / first) * 100
    }
    
    // Gia tri thay doi tuyet doi
    var changeValue: Double {
        guard let first = equityHistory.first, let last = equityHistory.last else {
            return 0
        }
        return last - first
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Tieu de
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Bien Dong Tai San")
                        .font(.caption)
                        .foregroundColor(Color.themeSecondaryText)
                    
                    Text("\(days) ngay gan day")
                        .font(.caption2)
                        .foregroundColor(Color.themeSecondaryText.opacity(0.7))
                }
                
                Spacer()
                
                // Chi bao thay doi
                VStack(alignment: .trailing, spacing: 2) {
                    HStack(spacing: 4) {
                        Image(systemName: isPositive ? "arrow.up.right" : "arrow.down.right")
                            .font(.caption)
                        Text(String(format: "%.2f%%", abs(changePercent)))
                            .font(.subheadline)
                            .fontWeight(.bold)
                    }
                    .foregroundColor(isPositive ? Color.themeNeonGreen : Color.themeNeonRed)
                    
                    Text(String(format: "%@$%.2f", isPositive ? "+" : "-", abs(changeValue)))
                        .font(.caption2)
                        .foregroundColor(Color.themeSecondaryText)
                }
            }
            
            // Bieu do
            if equityHistory.count >= 2 {
                GeometryReader { geometry in
                    ZStack {
                        // To mau gradient
                        LinearGradient(
                            gradient: Gradient(colors: [
                                (isPositive ? Color.themeGreen : Color.themeRed).opacity(0.3),
                                (isPositive ? Color.themeGreen : Color.themeRed).opacity(0.0)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .clipShape(AreaChartShape(data: normalizedData))
                        
                        // Duong
                        LineChartShape(data: normalizedData)
                            .stroke(
                                isPositive ? Color.themeNeonGreen : Color.themeNeonRed,
                                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                            )
                        
                        // Diem gia tri hien tai
                        if let lastPoint = getLastPoint(in: geometry.size) {
                            Circle()
                                .fill(isPositive ? Color.themeNeonGreen : Color.themeNeonRed)
                                .frame(width: 8, height: 8)
                                .shadow(color: (isPositive ? Color.themeNeonGreen : Color.themeNeonRed).opacity(0.5), radius: 4)
                                .position(lastPoint)
                        }
                    }
                }
                .frame(height: 100)
            } else {
                // Trang thai trong
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "arrow.up.right")
                            .font(.title)
                            .foregroundColor(Color.themeSecondaryText)
                        Text("Chua co du lieu")
                            .font(.caption)
                            .foregroundColor(Color.themeSecondaryText)
                    }
                    Spacer()
                }
                .frame(height: 100)
            }
        }
        .padding()
        .background(Color.themeSecondaryBackground)
        .cornerRadius(16)
    }
    
    // Chuan hoa du lieu ve pham vi 0-1
    var normalizedData: [Double] {
        guard let minVal = equityHistory.min(), let maxVal = equityHistory.max() else {
            return []
        }
        let range = maxVal - minVal
        if range == 0 {
            return equityHistory.map { _ in 0.5 }
        }
        return equityHistory.map { ($0 - minVal) / range }
    }
    
    // Lay vi tri diem cuoi cung
    func getLastPoint(in size: CGSize) -> CGPoint? {
        guard !normalizedData.isEmpty else { return nil }
        let xStep = size.width / CGFloat(max(normalizedData.count - 1, 1))
        let lastIndex = normalizedData.count - 1
        let x = CGFloat(lastIndex) * xStep
        let y = size.height * (1 - CGFloat(normalizedData[lastIndex]))
        return CGPoint(x: x, y: y)
    }
}

// MARK: - Hinh dang Bieu do Duong
struct LineChartShape: Shape {
    let data: [Double]
    
    func path(in rect: CGRect) -> Path {
        guard data.count >= 2 else { return Path() }
        
        var path = Path()
        let xStep = rect.width / CGFloat(data.count - 1)
        
        for (index, value) in data.enumerated() {
            let x = CGFloat(index) * xStep
            let y = rect.height * (1 - CGFloat(value))
            
            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        
        return path
    }
}

// MARK: - Hinh dang Bieu do Vung (de to mau gradient)
struct AreaChartShape: Shape {
    let data: [Double]
    
    func path(in rect: CGRect) -> Path {
        guard data.count >= 2 else { return Path() }
        
        var path = Path()
        let xStep = rect.width / CGFloat(data.count - 1)
        
        // Start at bottom left
        path.move(to: CGPoint(x: 0, y: rect.height))
        
        // Draw to first point
        path.addLine(to: CGPoint(x: 0, y: rect.height * (1 - CGFloat(data[0]))))
        
        // Draw line through all points
        for (index, value) in data.enumerated() {
            let x = CGFloat(index) * xStep
            let y = rect.height * (1 - CGFloat(value))
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        // Close at bottom right
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        
        return path
    }
}

struct EquityCurveView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            EquityCurveView(equityHistory: [10000, 10200, 10150, 10400, 10350, 10600, 10800])
            EquityCurveView(equityHistory: [10000, 9800, 9900, 9600, 9700, 9500, 9400])
        }
        .padding()
        .background(Color.themeBackground)
        .preferredColorScheme(.dark)
    }
}
