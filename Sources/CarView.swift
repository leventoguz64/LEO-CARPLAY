import SwiftUI

struct CarView: View {
    @Binding var selectedTab: Int
    @State private var openBrowser = false
    @State private var openYouTube = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Bağlantı Durum Kartı
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Image(systemName: "car.front.waves.up.fill")
                            .font(.title2)
                            .foregroundColor(.neonLime)
                        Text("Araç Modu Hazır")
                            .font(.title2.bold())
                        Text("Yatay veya tam ekran kullanıma uygun")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
                .padding()
                .background(Color.cardDark)
                .cornerRadius(18)

                Text("Araç ekranında göster")
                    .font(.title3.bold())

                // 4'lü Kısayol Izgarası
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    CarGridCard(icon: "play.rectangle.fill", title: "YouTube", subtitle: "Video ve Müzik", highlight: true) {
                        openYouTube = true
                    }
                    CarGridCard(icon: "globe", title: "Tarayıcı", subtitle: "Bir web sitesi", highlight: false) {
                        openBrowser = true
                    }
                    CarGridCard(icon: "play.square.stack.fill", title: "Medya", subtitle: "Canlı TV & IPTV", highlight: false) {
                        selectedTab = 0
                    }
                    CarGridCard(icon: "map.fill", title: "Harita", subtitle: "Navigasyon", highlight: false) {
                        selectedTab = 1
                    }
                }

                // Uyarı Kutusu
                HStack(spacing: 12) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.cyan)
                        .font(.title3)
                    Text("Videoyu yalnızca araç park halindeyken veya yolcu olarak kullanın.")
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
                .padding()
                .background(Color.cardDark)
                .cornerRadius(14)
            }
            .padding()
        }
        .fullScreenCover(isPresented: $openYouTube) {
            WebPlayerSheet(title: "YouTube", urlString: "https://youtube.com")
        }
        .fullScreenCover(isPresented: $openBrowser) {
            WebPlayerSheet(title: "Web Tarayıcı", urlString: "https://google.com")
        }
    }
}

struct CarGridCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let highlight: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: icon)
                    .font(.title2)
                    .padding(10)
                    .background(highlight ? Color.neonLime : Color.black.opacity(0.5))
                    .foregroundColor(highlight ? .black : .neonLime)
                    .cornerRadius(12)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.cardDark)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(highlight ? Color.neonLime : Color.clear, lineWidth: 1.5)
            )
            .cornerRadius(18)
        }
    }
}
