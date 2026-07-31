import AudioToolbox
import Combine
import Foundation
import UIKit

@MainActor
final class SoundPlayer: ObservableObject {
    @Published var soundIDText = "1104"
    @Published var recentIDs: [UInt32] = []
    @Published var favoriteIDs: [UInt32] = []
    @Published var errorMessage: String?

    @Published var startIDText = "1100"
    @Published var endIDText = "1120"
    @Published var interval: TimeInterval = 1.0
    @Published var sequenceCurrentID: UInt32?
    @Published var isSequencePlaying = false
    @Published var isSequencePaused = false

    private let lastIDKey = "lastSoundID"
    private let recentIDsKey = "recentSoundIDs"
    private let favoriteIDsKey = "favoriteSoundIDs"
    private var sequenceTimer: Timer?
    private var sequenceNextID: UInt32?
    private var sequenceEndID: UInt32?

    init() {
        let defaults = UserDefaults.standard
        soundIDText = defaults.string(forKey: lastIDKey) ?? "1104"
        recentIDs = Self.loadIDs(forKey: recentIDsKey)
        favoriteIDs = Self.loadIDs(forKey: favoriteIDsKey)
    }

    deinit {
        sequenceTimer?.invalidate()
    }

    func playCurrentID() {
        guard let id = validID(from: soundIDText) else {
            showInvalidIDError()
            return
        }
        play(id)
    }

    func changeCurrentID(by amount: Int) {
        guard let current = validID(from: soundIDText) else {
            showInvalidIDError()
            return
        }

        let result = Int64(current) + Int64(amount)
        guard result >= 0, result <= Int64(UInt32.max) else {
            showInvalidIDError()
            return
        }

        soundIDText = String(result)
        playCurrentID()
    }

    func copyCurrentID() {
        guard validID(from: soundIDText) != nil else {
            showInvalidIDError()
            return
        }
        UIPasteboard.general.string = soundIDText
    }

    func toggleFavorite() {
        guard let id = validID(from: soundIDText) else {
            showInvalidIDError()
            return
        }

        if let index = favoriteIDs.firstIndex(of: id) {
            favoriteIDs.remove(at: index)
        } else {
            favoriteIDs.insert(id, at: 0)
        }
        saveFavorites()
    }

    func removeFavorites(at offsets: IndexSet) {
        favoriteIDs.remove(atOffsets: offsets)
        saveFavorites()
    }

    func isFavorite(_ id: UInt32) -> Bool {
        favoriteIDs.contains(id)
    }

    var isCurrentIDFavorite: Bool {
        guard let id = validID(from: soundIDText) else { return false }
        return isFavorite(id)
    }

    func removeFavorite(_ id: UInt32) {
        guard let index = favoriteIDs.firstIndex(of: id) else { return }
        favoriteIDs.remove(at: index)
        saveFavorites()
    }

    func startSequence() {
        if isSequencePaused, let nextID = sequenceNextID, let endID = sequenceEndID, nextID <= endID {
            isSequencePaused = false
            isSequencePlaying = true
            scheduleSequenceTimer()
            return
        }

        guard let startID = validID(from: startIDText),
              let endID = validID(from: endIDText),
              startID <= endID else {
            showInvalidIDError()
            return
        }

        stopSequence()
        sequenceEndID = endID
        sequenceNextID = startID
        isSequencePlaying = true
        isSequencePaused = false
        playNextInSequence()
        scheduleSequenceTimer()
    }

    func pauseSequence() {
        guard isSequencePlaying else { return }
        sequenceTimer?.invalidate()
        sequenceTimer = nil
        isSequencePlaying = false
        isSequencePaused = true
    }

    func stopSequence() {
        sequenceTimer?.invalidate()
        sequenceTimer = nil
        isSequencePlaying = false
        isSequencePaused = false
        sequenceNextID = nil
        sequenceEndID = nil
    }

    private func scheduleSequenceTimer() {
        sequenceTimer?.invalidate()
        sequenceTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.playNextInSequence()
            }
        }
    }

    private func playNextInSequence() {
        guard let nextID = sequenceNextID, let endID = sequenceEndID else {
            stopSequence()
            return
        }
        guard nextID <= endID else {
            stopSequence()
            return
        }

        sequenceCurrentID = nextID
        soundIDText = String(nextID)
        play(nextID)
        sequenceNextID = nextID == UInt32.max ? nil : nextID + 1
    }

    func play(_ id: UInt32) {
        errorMessage = nil
        soundIDText = String(id)
        UserDefaults.standard.set(soundIDText, forKey: lastIDKey)
        AudioServicesPlaySystemSound(SystemSoundID(id))

        recentIDs.removeAll { $0 == id }
        recentIDs.insert(id, at: 0)
        recentIDs = Array(recentIDs.prefix(20))
        saveRecents()
    }

    private func validID(from text: String) -> UInt32? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.allSatisfy({ $0.isNumber }) else { return nil }
        return UInt32(trimmed)
    }

    private func showInvalidIDError() {
        errorMessage = "올바른 Sound ID를 입력하세요."
    }

    private func saveRecents() {
        save(recentIDs, forKey: recentIDsKey)
    }

    func saveFavorites() {
        save(favoriteIDs, forKey: favoriteIDsKey)
    }

    private func save(_ ids: [UInt32], forKey key: String) {
        if let data = try? JSONEncoder().encode(ids) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private static func loadIDs(forKey key: String) -> [UInt32] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let ids = try? JSONDecoder().decode([UInt32].self, from: data) else {
            return []
        }
        return ids
    }
}
