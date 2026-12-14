import SwiftUI

struct SettingsView: View {
    @AppStorage("streamQuality") private var streamQuality = "Otomatik"
    @AppStorage("speedGaugeStyle") private var speedGaugeStyle = "Halka"
    @AppStorage("keepScreenAwake") private var keepScreenAwake = true
    @AppStorage("autoLandscape") private var autoLandscape = false

    let qualities = ["Otomatik", "1080p Full HD", "720p HD", "480p Veri Tasarrufu"]
    let gaugeStyles = ["Halka", "Dijital", "Kapalı"]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("PREFERANSLAR")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.neonLime)

                    Text("Ayarlar")
                        .font(.largeTitle)
                        .fontWeight(.heavy)

                    HStack(spacing: 14) {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .padding(12)
                            .background(Color.neonLime.opacity(0.2))
                            .foregroundColor(.neonLime)
                            .cornerRadius(12)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("AracTV Açık Kaynak")
                                .font(.headline)
                            Text("YouTube, Harita ve IPTV modülleri aktif.")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.cardDark)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.neonLime.opacity(0.5), lineWidth: 1))
                    .cornerRadius(16)

                    VStack(spacing: 0) {
                        HStack {
                            Image(systemName: "bolt.fill").foregroundColor(.neonLime)
                            Text("Yayın kalitesi")
                            Spacer()
                            Picker("", selection: $streamQuality) {
                                ForEach(qualities, id: \.self) { Text($0) }
                            }
                            .pickerStyle(.menu)
                            .tint(.gray)
                        }
                        .padding()

                        Divider().background(Color.gray.opacity(0.3))

                        HStack {
                            Image(systemName: "speedometer").foregroundColor(.neonLime)
                            Text("Sürüş göstergesi")
                            Spacer()
                            Picker("", selection: $speedGaugeStyle) {
                                ForEach(gaugeStyles, id: \.self) { Text($0) }
                            }
                            .pickerStyle(.menu)
                            .tint(.gray)
                        }
                        .padding()

                        Divider().background(Color.gray.opacity(0.3))

                        Toggle(isOn: $keepScreenAwake) {
                            HStack {
                                Image(systemName: "sun.max.fill").foregroundColor(.neonLime)
                                Text("Sürüşte ekranı açık tut")
                            }
                        }
                        .tint(.neonLime)
                        .padding()
                        .onChange(of: keepScreenAwake) { newValue in
                            UIApplication.shared.isIdleTimerDisabled = newValue
                        }

                        Divider().background(Color.gray.opacity(0.3))

                        Toggle(isOn: $autoLandscape) {
                            HStack {
                                Image(systemName: "car.fill").foregroundColor(.neonLime)
                                Text("Geniş ekran modu")
                            }
                        }
                        .tint(.neonLime)
                        .padding()
                    }
                    .background(Color.cardDark)
                    .cornerRadius(16)
                }
                .padding()
            }
            .background(Color.bgBlack.ignoresSafeArea())
            .navigationBarHidden(true)
        }
    }
}
