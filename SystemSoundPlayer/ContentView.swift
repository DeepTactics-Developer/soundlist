import SwiftUI

struct ContentView: View {
    @StateObject private var player = SoundPlayer()
    @FocusState private var isSoundIDFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    soundIDSection
                    sequenceSection
                    recentSection
                    favoritesSection
                }
                .padding()
            }
            .navigationTitle("System Sound Player")
            .navigationBarTitleDisplayMode(.inline)
            .alert("입력 오류", isPresented: errorPresented) {
                Button("확인", role: .cancel) { player.errorMessage = nil }
            } message: {
                Text(player.errorMessage ?? "")
            }
        }
        .onDisappear { player.stopSequence() }
    }

    private var soundIDSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sound ID")
                .font(.title2.bold())

            HStack {
                TextField("1104", text: $player.soundIDText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .font(.title3.monospacedDigit())
                    .focused($isSoundIDFocused)

                Button(action: player.toggleFavorite) {
                    Image(systemName: player.isCurrentIDFavorite ? "star.fill" : "star")
                        .font(.title2)
                        .frame(width: 48, height: 48)
                }
                .tint(.yellow)
                .accessibilityLabel("즐겨찾기")
            }

            Button(action: player.playCurrentID) {
                Label("재생", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            HStack(spacing: 12) {
                changeButton("-10", amount: -10)
                changeButton("-1", amount: -1)
                changeButton("+1", amount: 1)
                changeButton("+10", amount: 10)
            }

            Button(action: player.copyCurrentID) {
                Label("Sound ID 복사", systemImage: "doc.on.doc")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
        }
    }

    private var sequenceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("연속 재생")
                .font(.title2.bold())

            if let currentID = player.sequenceCurrentID {
                Text(String(currentID))
                    .font(.system(size: 42, weight: .bold, design: .rounded).monospacedDigit())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .accessibilityLabel("현재 재생 중인 ID: \(currentID)")
            }

            HStack {
                labeledField("시작 ID", text: $player.startIDText)
                labeledField("종료 ID", text: $player.endIDText)
            }

            Picker("재생 간격", selection: $player.interval) {
                Text("0.5초").tag(0.5)
                Text("1초").tag(1.0)
                Text("2초").tag(2.0)
            }
            .pickerStyle(.segmented)

            HStack(spacing: 12) {
                Button(action: player.startSequence) {
                    Label(player.isSequencePaused ? "재개" : "시작", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Button(action: player.pauseSequence) {
                    Label("일시정지", systemImage: "pause.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(!player.isSequencePlaying)

                Button(action: player.stopSequence) {
                    Label("정지", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(!player.isSequencePlaying && !player.isSequencePaused)
            }
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("최근 재생")
                .font(.title2.bold())
            if player.recentIDs.isEmpty {
                emptyText("아직 재생한 Sound ID가 없습니다.")
            } else {
                idGrid(player.recentIDs)
            }
        }
    }

    private var favoritesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("즐겨찾기")
                .font(.title2.bold())
            if player.favoriteIDs.isEmpty {
                emptyText("별 버튼을 눌러 Sound ID를 저장하세요.")
            } else {
                ForEach(player.favoriteIDs, id: \.self) { id in
                    HStack {
                        Button(String(id)) { player.play(id) }
                            .font(.title3.monospacedDigit())
                        Spacer()
                        Button(role: .destructive) { player.removeFavorite(id) } label: {
                            Image(systemName: "trash")
                        }
                        .accessibilityLabel("즐겨찾기 \(id) 삭제")
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var errorPresented: Binding<Bool> {
        Binding(get: { player.errorMessage != nil }, set: { if !$0 { player.errorMessage = nil } })
    }

    private func changeButton(_ title: String, amount: Int) -> some View {
        Button(title) { player.changeCurrentID(by: amount) }
            .frame(maxWidth: .infinity, minHeight: 48)
            .buttonStyle(.bordered)
            .font(.headline)
    }

    private func labeledField(_ title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline)
            TextField(title, text: text)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .font(.body.monospacedDigit())
        }
    }

    private func idGrid(_ ids: [UInt32]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 82), spacing: 8)], spacing: 8) {
            ForEach(ids, id: \.self) { id in
                Button(String(id)) { player.play(id) }
                    .buttonStyle(.bordered)
                    .font(.body.monospacedDigit())
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
    }

    private func emptyText(_ text: String) -> some View {
        Text(text)
            .foregroundStyle(.secondary)
            .padding(.vertical, 8)
    }
}
