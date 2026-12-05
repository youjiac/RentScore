import SwiftUI
import PhotosUI

@main
struct RentScoreApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

enum RoomType: String, CaseIterable, Identifiable {
    case suite = "套房", shared = "雅房", whole = "整層"
    var id: Self { self }
}

struct Listing: Identifiable {
    let id = UUID()
    var name: String
    var type: RoomType
    var rent: Double
    var size: Int
    var floor: Int
    var window: Bool
    var cooking: Bool
    var elevator: Bool
    var taxReceipt: Bool
    var pets: Bool
    var quiet: Double
    var visitDate: Date
    var moveInDays: Set<DateComponents>
    var tag: Color
    var note: String
    var photo: Image?

    /// 0–100 分，權重：每坪租金 35、硬體條件 40、安靜 15、樓層 10
    var score: Int {
        let perPing = rent / Double(max(size, 1))
        let price = max(0, min(1, (2500 - perPing) / 1500)) * 35
        let features = [window, cooking, elevator || floor <= 3, taxReceipt, pets]
            .filter { $0 }.count
        let hardware = Double(features) / 5 * 40
        let noise = quiet / 5 * 15
        let floorScore = (2...8).contains(floor) ? 10.0 : 5.0
        return Int((price + hardware + noise + floorScore).rounded())
    }

    var perPing: Int { Int(rent / Double(max(size, 1))) }
}

struct ContentView: View {
    @State private var listings: [Listing] = []
    @State private var showForm = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(listings.sorted { $0.score > $1.score }) { item in
                    ListingRow(listing: item)
                        .contextMenu {
                            Button("複製一份", systemImage: "plus.square.on.square") {
                                var copy = item
                                copy.name += "（複本）"
                                listings.append(Listing(name: copy.name, type: copy.type, rent: copy.rent, size: copy.size,
                                                        floor: copy.floor, window: copy.window, cooking: copy.cooking,
                                                        elevator: copy.elevator, taxReceipt: copy.taxReceipt, pets: copy.pets,
                                                        quiet: copy.quiet, visitDate: copy.visitDate, moveInDays: copy.moveInDays,
                                                        tag: copy.tag, note: copy.note, photo: copy.photo))
                            }
                            Button("刪除", systemImage: "trash", role: .destructive) {
                                listings.removeAll { $0.id == item.id }
                            }
                        }
                }
            }
            .overlay {
                if listings.isEmpty {
                    ContentUnavailableView("還沒有看過的房子", systemImage: "house",
                                           description: Text("看完一間就記下來，自動排名"))
                }
            }
            .navigationTitle("看房評分")
            .toolbar {
                Button("新增", systemImage: "plus") { showForm = true }
                    .accessibilityIdentifier("addButton")
            }
            .sheet(isPresented: $showForm) {
                ListingForm { listings.append($0) }
            }
        }
    }
}

struct ListingRow: View {
    let listing: Listing

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().stroke(.quaternary, lineWidth: 5)
                Circle()
                    .trim(from: 0, to: Double(listing.score) / 100)
                    .stroke(listing.tag, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(listing.score)").font(.headline.monospacedDigit())
            }
            .frame(width: 52, height: 52)

            VStack(alignment: .leading, spacing: 4) {
                Text(listing.name).font(.headline)
                Text("\(listing.type.rawValue)・\(listing.size) 坪・$\(Int(listing.rent))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("每坪 $\(listing.perPing)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            if let photo = listing.photo {
                photo.resizable().scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(.vertical, 4)
    }
}

struct ListingForm: View {
    let onSave: (Listing) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var type = RoomType.suite
    @State private var rent = 9000.0
    @State private var size = 6
    @State private var floor = 3
    @State private var window = true
    @State private var cooking = false
    @State private var elevator = false
    @State private var taxReceipt = false
    @State private var pets = false
    @State private var quiet = 3.0
    @State private var visitDate = Date()
    @State private var moveInDays: Set<DateComponents> = []
    @State private var tag = Color.blue
    @State private var note = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photo: Image?

    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false
    @State private var saved: Listing?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("名稱或地址", text: $name)
                        .accessibilityIdentifier("nameField")
                    Picker("類型", selection: $type) {
                        ForEach(RoomType.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("typePicker")
                    ColorPicker("標籤顏色", selection: $tag, supportsOpacity: false)
                        .accessibilityIdentifier("colorPicker")
                }

                Section("租金與坪數") {
                    LabeledContent("月租", value: "$\(Int(rent))")
                    Slider(value: $rent, in: 3000...40000, step: 500)
                        .accessibilityIdentifier("rentSlider")
                    Stepper("\(size) 坪", value: $size, in: 2...60)
                        .accessibilityIdentifier("sizeStepper")
                    Stepper("\(floor) 樓", value: $floor, in: 1...30)
                        .accessibilityIdentifier("floorStepper")
                }

                Section("條件") {
                    Toggle("對外窗", isOn: $window)
                    Toggle("可開伙", isOn: $cooking)
                    Toggle("電梯", isOn: $elevator)
                    Toggle("可報稅／租補", isOn: $taxReceipt)
                    Toggle("可養寵物", isOn: $pets)
                    VStack(alignment: .leading) {
                        Text("安靜程度 \(Int(quiet))/5")
                        Slider(value: $quiet, in: 1...5, step: 1)
                            .accessibilityIdentifier("quietSlider")
                    }
                }

                Section("時間") {
                    DatePicker("看房日", selection: $visitDate, displayedComponents: [.date, .hourAndMinute])
                        .accessibilityIdentifier("visitDatePicker")
                    MultiDatePicker("可入住日", selection: $moveInDays, in: Date()...)
                        .accessibilityIdentifier("moveInPicker")
                }

                Section("照片與筆記") {
                    PhotosPicker(photo == nil ? "加照片" : "換照片", selection: $photoItem, matching: .images)
                        .accessibilityIdentifier("photoPicker")
                    if let photo {
                        photo.resizable().scaledToFill()
                            .frame(height: 160)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    TextEditor(text: $note)
                        .frame(minHeight: 80)
                        .accessibilityIdentifier("noteEditor")
                        .contextMenu {
                            Button("水壓弱") { note += "水壓弱 " }
                            Button("有壁癌") { note += "有壁癌 " }
                            Button("房東好溝通") { note += "房東好溝通 " }
                        }
                }
            }
            .navigationTitle("新增房子")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("評分", action: evaluate).accessibilityIdentifier("evaluateButton") }
            }
            .onChange(of: type) { _, new in
                if new == .whole && size < 12 { size = 12 }
            }
            .onChange(of: photoItem) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        photo = Image(uiImage: image)
                    }
                }
            }
            .alert(alertTitle, isPresented: $showAlert) {
                if let saved {
                    Button("加入清單") { onSave(saved); dismiss() }
                    Button("再改改", role: .cancel) {}
                } else {
                    Button("好", role: .cancel) {}
                }
            } message: {
                Text(alertMessage)
            }
        }
    }

    private func evaluate() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            saved = nil
            alertTitle = "還沒填名稱"
            alertMessage = "寫地址或社區名，之後才認得出來"
            showAlert = true
            return
        }
        let listing = Listing(name: trimmed, type: type, rent: rent, size: size, floor: floor, window: window,
                              cooking: cooking, elevator: elevator, taxReceipt: taxReceipt, pets: pets,
                              quiet: quiet, visitDate: visitDate, moveInDays: moveInDays, tag: tag,
                              note: note, photo: photo)
        saved = listing
        alertTitle = "\(listing.score) 分"
        alertMessage = listing.score >= 70 ? "條件不錯，可以認真考慮" : listing.score >= 50 ? "普通，多比較幾間" : "建議再看看"
        showAlert = true
    }
}

#Preview { ContentView() }
