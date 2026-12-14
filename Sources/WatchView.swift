import SwiftUI

struct ChannelItem: Identifiable, Codable, Equatable {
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
    @State private var isEditMode = false

    @State private var channels: [ChannelItem] = []

    let filters = ["Tüm kaynaklar", "YouTube", "M3U8 / TV"]
    private let storageKey = "SavedChannels_LeoPlay_v1"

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
                // Üst Başlık ve Ekle / Düzenle Butonları
                HStack {
                    Text("İzle")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)

                    Spacer()

                    Button(action: {
                        withAnimation { isEditMode.toggle() }
                    }) {
                        Image(systemName: isEditMode ? "checkmark.circle.fill" : "trash.circle.fill")
                            .font(.title2)
                            .foregroundColor(isEditMode ? .green : .red)
                    }

                    Button(action: { showAddSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(Color(red: 0.8, green: 1.0, blue: 0.0))
                    }
                }
                .padding(.top, 8)

                // Arama Kutusu
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Kanal veya platform ara...", text: $searchText)
                        .foregroundColor(.white)
                }
                .padding(12)
                .background(Color(white: 0.14))
                .cornerRadius(12)

                // Filtre Butonları
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(filters, id: \.self) { filter in
                            Button(action: { selectedFilter = filter }) {
                                Text(filter)
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedFilter == filter ? Color(red: 0.8, green: 1.0, blue: 0.0) : Color(white: 0.16))
                                    .foregroundColor(selectedFilter == filter ? .black : .white)
                                    .cornerRadius(20)
                            }
                        }
                    }
                }

                HStack {
                    Text("Kanallar ve Platformlar")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                    Spacer()
                    if isEditMode {
                        Text("Silmek için kırmızı X'e basın")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }

                // Kanal Kartları Izgarası
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    ForEach(filteredChannels) { channel in
                        ZStack(alignment: .topTrailing) {
                            Button(action: {
                                if !isEditMode {
                                    activeChannel = channel
                                }
                            }) {
                                VStack(alignment: .leading, spacing: 10) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.black.opacity(0.6))
                                            .frame(height: 64)

                                        Image(systemName: channel.isWeb ? "play.rectangle.fill" : "antenna.radiowaves.left.and.right")
                                            .font(.title)
                                            .foregroundColor(channel.isWeb ? .red : Color(red: 0.8, green: 1.0, blue: 0.0))
                                    }

                                    Text(channel.name)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .lineLimit(1)

                                    Text(channel.category)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .padding(12)
                                .background(Color(white: 0.13))
                                .cornerRadius(16)
                            }
                            .contextMenu {
                                Button(role: .destructive) {
                                    deleteChannel(channel)
                                } label: {
                                    Label("Kanalı Sil", systemImage: "trash")
                                }
                            }

                            if isEditMode {
                                Button(action: {
                                    deleteChannel(channel)
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.red)
                                        .background(Color.black.clipShape(Circle()))
                                }
                                .offset(x: 6, y: -6)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color.black.ignoresSafeArea())
        .onAppear {
            loadChannels()
        }
        .sheet(isPresented: $showAddSheet) {
            NavigationView {
                Form {
                    Section(header: Text("Yeni Kanal / Platform Bilgileri")) {
                        TextField("Kanal Adı (Örn: ATV Canlı)", text: $newName)
                        TextField("Link (https://... veya .m3u8)", text: $newURL)
                            .keyboardType(.URL)
                            .autocapitalization(.none)
                    }
                }
                .navigationTitle("Yeni Kaynak Ekle")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("İptal") { showAddSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Kaydet") {
                            addNewChannel()
                        }
                        .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty || newURL.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
        .fullScreenCover(item: $activeChannel) { channel in
            if channel.isWeb, let url = URL(string: channel.url) {
                WebPlayerSheet(title: channel.name, url: url)
            } else {
                StreamPlayerSheet(title: channel.name, streamURL: channel.url)
            }
        }
    }

    private func loadChannels() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([ChannelItem].self, from: data) {
            channels = decoded
        } else {
            channels = [
                ChannelItem(name: "YouTube", category: "Video", url: "https://youtube.com", isWeb: true),
                ChannelItem(name: "TRT 1 Canlı", category: "Ulusal", url: "https://tabii.com", isWeb: true),
                ChannelItem(name: "TRT Haber", category: "Haber", url: "https://trthaber.com", isWeb: true)
            ]
            saveChannels()
        }
    }

    private func saveChannels() {
        if let encoded = try? JSONEncoder().encode(channels) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }

    private func addNewChannel() {
        var cleanURL = newURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanURL.hasPrefix("http") {
            cleanURL = "https://" + cleanURL
        }
        let isStream = cleanURL.lowercased().contains(".m3u8")
        let item = ChannelItem(
            name: newName.trimmingCharacters(in: .whitespacesAndNewlines),
            category: isStream ? "Canlı TV" : "Web / Video",
            url: cleanURL,
            isWeb: !isStream
        )
        channels.append(item)
        saveChannels()
        newName = ""
        newURL = ""
        showAddSheet = false
    }

    private func deleteChannel(_ channel: ChannelItem) {
        withAnimation {
            channels.removeAll { $0.id == channel.id }
            saveChannels()
        }
    }
}
