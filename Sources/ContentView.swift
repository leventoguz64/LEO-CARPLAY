import SwiftUI
import WebKit
import AVKit

extension Color {
    static let neonLime = Color(red: 0.78, green: 0.96, blue: 0.25)
    static let cardDark = Color(red: 0.11, green: 0.12, blue: 0.11)
    static let bgBlack = Color(red: 0.05, green: 0.06, blue: 0.05)
}

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.bgBlack.ignoresSafeArea()

            Group {
                switch selectedTab {
                case 0: WatchView()
                case 1: MapView()
                case 2: CarView(selectedTab: $selectedTab)
                case 3: SettingsView()
                default: WatchView()
                }
            }
            .padding(.bottom, 75)

            // LeyTV Tarzı Alt Menü Çubuğu
            HStack(spacing: 8) {
                TabButton(icon: "play.rectangle.fill", title: "İzle", isSelected: selectedTab == 0) { selectedTab = 0 }
                TabButton(icon: "map.fill", title: "Harita", isSelected: selectedTab == 1) { selectedTab = 1 }
                TabButton(icon: "car.fill", title: "Araç", isSelected: selectedTab == 2) { selectedTab = 2 }
                TabButton(icon: "slider.horizontal.3", title: "Ayarlar", isSelected: selectedTab == 3) { selectedTab = 3 }
            }
            .padding(8)
            .background(Color.cardDark)
            .cornerRadius(24)
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
}

struct TabButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.caption2)
                    .fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isSelected ? Color.neonLime : Color.clear)
            .foregroundColor(isSelected ? .black : .gray)
            .cornerRadius(18)
        }
    }
}

// Ortak Web / YouTube Görünümü
struct WebPlayerSheet: View {
    let title: String
    let urlString: String
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            WebViewBox(url: URL(string: urlString)!)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Kapat") { dismiss() }
                            .foregroundColor(.neonLime)
                    }
                }
        }
    }
}

struct WebViewBox: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        webView.load(URLRequest(url: url))
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

// M3U8 Canlı TV Oynatıcı
struct StreamPlayerSheet: View {
    let title: String
    let streamURL: String
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            if let url = URL(string: streamURL) {
                VideoPlayer(player: AVPlayer(url: url))
                    .ignoresSafeArea()
            }
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.largeTitle)
                    .foregroundColor(.neonLime)
                    .padding()
            }
        }
    }
}
