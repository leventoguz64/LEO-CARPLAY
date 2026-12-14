import SwiftUI

struct ChannelItem: Identifiable, Codable {
    var id = UUID()
    let name: String
    let category: String
    let url: String
    let isWeb: Bool
}

struct WatchView: View {
    @State private var searchText = ""
    @State private var selectedFilter = "Tüm kaynaklar"
    @State private var showAddSheet = false
    @State private var newName = ""
    @State private var newURL = ""
    @State private var activeChannel: ChannelItem?

    @State private var channels: [ChannelItem] = [
        ChannelItem(name: "YouTube", category: "Video", url: "https://youtube.com", isWeb: true),
        ChannelItem(name: "TRT 1 Canlı", category: "Ulusal", url: "https://trt.com.tr", isWeb: false),
        ChannelItem(name: "TRT Haber", category: "Haber", url: "https://trt.com.tr", isWeb: false),
        ChannelItem(name: "TRT Müzik", category: "Müzik", url: "https://trt.com.tr", isWeb: false),
        ChannelItem(name: "TRT 2", category: "Kültür", url: "https://trt.com.tr", isWeb: false)
    ]

    let filters = ["Tüm kaynaklar", "YouTube", "M3U8 / TV"]

    var filteredChannels: [ChannelItem] {
        channels.filter { item in
            let matchesSearch = searchText.isEmpty || item.name.localizedCaseInsensitiveContains(searchText)
            if selectedFilter == "YouTube" { return matchesSearch && item.isWeb }
            if selectedFilter == "M3U8 / TV" { return matchesSearch && !item.isWeb }
            return matchesSearch
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Üst Başlık ve + Butonu
                HStack {
                    Text("İzle")
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                    Spacer()
                    Button(action: {
                        activeChannel = ChannelItem(name: "YouTube", category: "Video", url: "https://youtube.com", isWeb: true)
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "play.rectangle.fill")
                            Text("YouTube")
                                .fontWeight(.bold)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                    }
                    Button(action: { showAddSheet = true }) {
                        Image(systemName: "plus")
                            .font(.title3.bold())
                            .padding(10)
                            .background(Color.cardDark)
                            .foregroundColor(.neonLime)
                            .clipShape(Circle())
                    }
                }

                // Arama Çubuğu
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.gray)
                    TextField("Kanal, YouTube veya link ara...", text: $searchText)
                }
                .padding(12)
                .background(Color.cardDark)
                .cornerRadius(14)

                // Durum Kartı (Sınırsız Açık Kaynak Plan)
                HStack {
                    Image(systemName: "infinity.circle.fill")
                        .font(.title)
                        .foregroundColor(.neonLime)
                    VStack(alignment: .leading) {
                        Text("Açık Kaynak Sürüm")
                            .font(.headline)
                        Text("Sınırsız oynatma aktif")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text("Sınırsız")
                        .font(.subheadline.bold())
                        .foregroundColor(.neonLime)
                }
                .padding()
                .background(Color.cardDark)
                .cornerRadius(16)

                // Filtre Butonları
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(filters, id: \.self) { filter in
                            Button(action: { selectedFilter = filter }) {
                                Text(filter)
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedFilter == filter ? Color.neonLime : Color.cardDark)
                                    .foregroundColor(selectedFilter == filter ? .black : .white)
                                    .cornerRadius(20)
                            }
                        }
                    }
                }

                // Kanallar / İçerikler
                Text("Kanallar ve Platformlar")
                    .font(.title3.bold())

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    ForEach(filteredChannels) { channel in
                        Button(action: { activeChannel = channel }) {
                            VStack(alignment: .leading, spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.black.opacity(0.6))
                                        .frame(height: 80)
                                    Image(systemName: channel.isWeb ? "play.tv.fill" : "antenna.radiowaves.left.and.right")
                                        .font(.largeTitle)
                                        .foregroundColor(channel.isWeb ? .red : .neonLime)
                                }
                                Text(channel.name)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(channel.category)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding(12)
                            .background(Color.cardDark)
                            .cornerRadius(16)
                        }
                    }
                }
            }
            .padding()
        }
        // Oynatıcı Açılışı
        .fullScreenCover(item: $activeChannel) { item in
            if item.isWeb {
                WebPlayerSheet(title: item.name, urlString: item.url)
            } else {
                StreamPlayerSheet(title: item.name, streamURL: item.url)
            }
        }
        // Yeni Link Ekleme Penceresi
        .sheet(isPresented: $showAddSheet) {
            NavigationView {
                Form {
                    Section(header: Text("Yeni Yayın veya Web Linki Ekle")) {
                        TextField("Başlık (Örn: Spor TV veya YouTube)", text: $newName)
                        TextField("URL (.m3u8 veya https://...)", text: $newURL)
                            .keyboardType(.URL)
                            .autocapitalization(.none)
                    }
                }
                .navigationTitle("Kaynak Ekle")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Kaydet") {
                            if !newName.isEmpty && !newURL.isEmpty {
                                let isWeb = !newURL.lowercased().contains(".m3u8")
                                channels.append(ChannelItem(name: newName, category: isWeb ? "Web" : "IPTV", url: newURL, isWeb: isWeb))
                                newName = ""
                                newURL = ""
                                showAddSheet = false
                            }
                        }
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        Button("İptal") { showAddSheet = false }
                    }
                }
            }
        }
    }
}
