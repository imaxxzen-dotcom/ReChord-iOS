import Foundation
import Combine
import UniformTypeIdentifiers

@MainActor
final class LibraryStore: ObservableObject {
    @Published private(set) var tracks: [Track] = []
    @Published var favoriteIDs: Set<UUID> = []

    private let metadataURL: URL

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        metadataURL = documents.appendingPathComponent("rechord-library.json")
        load()
    }

    var favorites: [Track] {
        tracks.filter { favoriteIDs.contains($0.id) }
    }

    func addImportedFiles(_ urls: [URL]) {
        for source in urls {
            let access = source.startAccessingSecurityScopedResource()
            defer { if access { source.stopAccessingSecurityScopedResource() } }

            let destination = documentsDirectory().appendingPathComponent(source.lastPathComponent)
            let uniqueDestination = uniqueURL(for: destination)

            do {
                try FileManager.default.copyItem(at: source, to: uniqueDestination)
                let name = uniqueDestination.deletingPathExtension().lastPathComponent
                let track = Track(title: name, fileName: uniqueDestination.lastPathComponent)
                tracks.append(track)
            } catch {
                print("Could not import \(source.lastPathComponent): \(error)")
            }
        }
        save()
    }

    func toggleFavorite(_ track: Track) {
        if favoriteIDs.contains(track.id) {
            favoriteIDs.remove(track.id)
        } else {
            favoriteIDs.insert(track.id)
        }
        save()
    }

    func fileURL(for track: Track) -> URL {
        documentsDirectory().appendingPathComponent(track.fileName)
    }

    private func documentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private func uniqueURL(for url: URL) -> URL {
        guard FileManager.default.fileExists(atPath: url.path) else { return url }
        let base = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension
        var index = 2
        while true {
            let candidate = url.deletingLastPathComponent()
                .appendingPathComponent("\(base) \(index)")
                .appendingPathExtension(ext)
            if !FileManager.default.fileExists(atPath: candidate.path) { return candidate }
            index += 1
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: metadataURL),
              let saved = try? JSONDecoder().decode(SavedLibrary.self, from: data) else { return }
        tracks = saved.tracks.filter { FileManager.default.fileExists(atPath: fileURL(for: $0).path) }
        favoriteIDs = saved.favoriteIDs
    }

    private func save() {
        let saved = SavedLibrary(tracks: tracks, favoriteIDs: favoriteIDs)
        guard let data = try? JSONEncoder().encode(saved) else { return }
        try? data.write(to: metadataURL, options: .atomic)
    }
}

private struct SavedLibrary: Codable {
    var tracks: [Track]
    var favoriteIDs: Set<UUID>
}
