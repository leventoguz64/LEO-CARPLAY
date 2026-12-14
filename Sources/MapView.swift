import SwiftUI
import MapKit
import CoreLocation

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 36.7867, longitude: 31.4431),
        span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
    )
    @Published var speedKmh: Int = 0

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        if loc.speed >= 0 {
            speedKmh = Int(loc.speed * 3.6)
        }
    }

    func centerOnUser() {
        if let loc = manager.location {
            region = MKCoordinateRegion(center: loc.coordinate, span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02))
        }
    }
}

struct PlacePin: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
}

struct MapView: View {
    @StateObject private var locManager = LocationManager()
    @State private var searchQuery = ""
    @State private var pins: [PlacePin] = []

    var body: some View {
        ZStack {
            Map(coordinateRegion: $locManager.region, showsUserLocation: true, annotationItems: pins) { pin in
                MapMarker(coordinate: pin.coordinate, tint: .green)
            }
            .ignoresSafeArea(edges: .top)

            VStack {
                // Üst Arama ve Kategori Butonları
                VStack(spacing: 10) {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(.gray)
                        TextField("Yer veya adres ara...", text: $searchQuery, onCommit: {
                            searchNearby(query: searchQuery)
                        })
                    }
                    .padding(12)
                    .background(Color.cardDark.opacity(0.95))
                    .cornerRadius(14)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            QuickPoiButton(icon: "fuelpump.fill", title: "Benzin") { searchNearby(query: "Akaryakıt İstasyonu") }
                            QuickPoiButton(icon: "bolt.car.fill", title: "Şarj") { searchNearby(query: "Elektrikli Araç Şarj") }
                            QuickPoiButton(icon: "p.circle.fill", title: "Otopark") { searchNearby(query: "Otopark") }
                            QuickPoiButton(icon: "cup.and.saucer.fill", title: "Kafe") { searchNearby(query: "Kafe") }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)

                Spacer()

                // Alt Hız Göstergesi ve Harita Kontrolleri
                HStack(alignment: .bottom) {
                    // Dijital Hız Göstergesi
                    VStack(spacing: 2) {
                        Text("\(locManager.speedKmh)")
                            .font(.title2.bold())
                            .foregroundColor(.neonLime)
                        Text("km/s")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    .frame(width: 60, height: 60)
                    .background(Color.cardDark.opacity(0.95))
                    .clipShape(Circle())

                    Spacer()

                    // Konum ve Zoom Butonları
                    VStack(spacing: 10) {
                        MapControlBtn(icon: "location.fill") { locManager.centerOnUser() }
                        MapControlBtn(icon: "plus") {
                            locManager.region.span.latitudeDelta *= 0.5
                            locManager.region.span.longitudeDelta *= 0.5
                        }
                        MapControlBtn(icon: "minus") {
                            locManager.region.span.latitudeDelta *= 2.0
                            locManager.region.span.longitudeDelta *= 2.0
                        }
                    }
                }
                .padding()
            }
        }
    }

    func searchNearby(query: String) {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = locManager.region
        MKLocalSearch(request: request).start { response, _ in
            guard let items = response?.mapItems else { return }
            pins = items.map { PlacePin(name: $0.name ?? "", coordinate: $0.placemark.coordinate) }
            if let first = items.first {
                locManager.region.center = first.placemark.coordinate
            }
        }
    }
}

struct QuickPoiButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).foregroundColor(.neonLime)
                Text(title).font(.subheadline.bold()).foregroundColor(.white)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.cardDark.opacity(0.95))
            .cornerRadius(20)
        }
    }
}

struct MapControlBtn: View {
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundColor(.neonLime)
                .frame(width: 44, height: 44)
                .background(Color.cardDark.opacity(0.95))
                .clipShape(Circle())
        }
    }
}
