//
//  NewsView.swift
//  CryptoSimulator
//
//  Man hinh tin tuc thi truong voi nhan cam xuc
//

import SwiftUI

struct NewsView: View {
    @EnvironmentObject var marketVM: MarketViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.themeBackground.ignoresSafeArea()
                
                if marketVM.marketNews.isEmpty {
                    VStack(spacing: 16) {
                        ProgressView()
                            .tint(Color.themeAccent)
                        Text("Dang tai tin tuc thi truong...")
                            .foregroundColor(Color.themeSecondaryText)
                    }
                } else {
                    List {
                        ForEach(marketVM.marketNews) { news in
                            NewsRowView(news: news)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Tin Tuc")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor.white]
                UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.white]
            }
        }
    }
}

struct NewsRowView: View {
    let news: MarketNews
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Hinh thu nho voi chi bao cam xuc
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.themeSecondaryBackground)
                    .frame(width: 80, height: 80)
                
                VStack(spacing: 4) {
                    Image(systemName: sentimentIcon)
                        .font(.title2)
                        .foregroundColor(sentimentColor)
                    
                    // Nhan cam xuc
                    Text(sentimentText)
                        .font(.system(size: 8, weight: .bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(sentimentColor.opacity(0.2))
                        .foregroundColor(sentimentColor)
                        .cornerRadius(4)
                }
            }
            
            // Noi dung
            VStack(alignment: .leading, spacing: 8) {
                Text(news.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Color.themeForeground)
                    .lineLimit(3)
                
                HStack {
                    Text(news.source)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(Color.themeAccent)
                    
                    Spacer()
                    
                    Text(timeAgo(news.timestamp))
                        .font(.caption2)
                        .foregroundColor(Color.themeSecondaryText)
                }
            }
        }
        .padding(12)
        .background(Color.themeSecondaryBackground.opacity(0.5))
        .cornerRadius(16)
        .padding(.vertical, 4)
    }
    
    // Bieu tuong cam xuc
    var sentimentIcon: String {
        switch news.sentiment {
        case .positive:
            return "arrow.up.right.circle.fill"
        case .negative:
            return "arrow.down.right.circle.fill"
        case .neutral:
            return "minus.circle.fill"
        }
    }
    
    // Mau cam xuc
    var sentimentColor: Color {
        switch news.sentiment {
        case .positive:
            return Color.themeNeonGreen
        case .negative:
            return Color.themeNeonRed
        case .neutral:
            return Color.themeNeutral
        }
    }
    
    // Van ban cam xuc
    var sentimentText: String {
        switch news.sentiment {
        case .positive:
            return "Tich Cuc"
        case .negative:
            return "Tieu Cuc"
        case .neutral:
            return "Trung Lap"
        }
    }
    
    func timeAgo(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

struct NewsView_Previews: PreviewProvider {
    static var previews: some View {
        NewsView()
            .environmentObject(MarketViewModel())
    }
}
