import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var library: LibraryStore
    @EnvironmentObject private var player: PlayerManager
    @State private var selectedTab = 0
    @State private var showingImporter = false
    @State private var searchText = ""

    private var filteredTracks: [Track] {
        guard !searchText.isEmpty else { return library.tracks }
        return library.tracks.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.artist.localizedCaseInsensitiveContains(searchText) ||
            $0.album.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        ZStack {
            ReChordTheme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                Group {
                    switch selectedTab {
                    case 0: homeView
                    case 1: albumsView
                    case 2: favoritesView
                    default: settingsView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                if let track = player.currentTrack {
                    miniPlayer(track)
                }
                tabBar
            }
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.audio, .mp3, .mpeg4Audio, .wav, .aiff],
            allowsMultipleSelection: true
        ) { result in
            if case .success(let urls) = result {
                library.addImportedFiles(urls)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("ReChord")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                Text(headerSubtitle)
                    .font(.caption)
                    .foregroundStyle(ReChordTheme.muted)
            }
            Spacer()
            Button { showingImporter = true } label: {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 44, height: 44)
                    .background(ReChordTheme.accent, in: Circle())
            }
            .accessibilityLabel("Import music")
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 18)
    }

    private var headerSubtitle: String {
        switch selectedTab {
        case 0: "YOUR MUSIC"
        case 1: "ALBUMS"
        case 2: "FAVOURITES"
        default: "SETTINGS"
        }
    }

    private var homeView: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(ReChordTheme.muted)
                TextField("Search songs, artists, albums", text: $searchText)
                    .tint(ReChordTheme.accent)
            }
            .padding(13)
            .background(ReChordTheme.panel, in: RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, 20)

            HStack {
                Text("YOUR LIBRARY")
                    .font(.caption.weight(.bold))
                    .tracking(1.5)
                    .foregroundStyle(ReChordTheme.muted)
                Spacer()
                Text("\(filteredTracks.count) TRACKS")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(ReChordTheme.muted)
            }
            .padding(.horizontal, 20)

            if filteredTracks.isEmpty {
                emptyLibrary
            } else {
                List {
                    ForEach(filteredTracks) { track in
                        trackRow(track)
                            .listRowBackground(Color.clear)
                            .listRowSeparatorTint(ReChordTheme.line)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
    }

    private var albumsView: some View {
        let albums = Dictionary(grouping: library.tracks, by: \.album)
        return List {
            ForEach(albums.keys.sorted(), id: \.self) { album in
                HStack(spacing: 13) {
                    artwork
                    VStack(alignment: .leading, spacing: 4) {
                        Text(album).font(.headline)
                        Text("\(albums[album]?.count ?? 0) songs")
                            .font(.caption).foregroundStyle(ReChordTheme.muted)
                    }
                }
                .listRowBackground(Color.clear)
                .listRowSeparatorTint(ReChordTheme.line)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .overlay {
            if library.tracks.isEmpty { emptyLibrary }
        }
    }

    private var favoritesView: some View {
        List {
            ForEach(library.favorites) { track in
                trackRow(track)
                    .listRowBackground(Color.clear)
                    .listRowSeparatorTint(ReChordTheme.line)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .overlay {
            if library.favorites.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "heart")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("No favourites yet")
                        .font(.headline)
                    Text("Tap the heart beside a track to save it here.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
        }
    }

    private var settingsView: some View {
        List {
            Section("PLAYBACK") {
                Label("Audio output uses iOS system routing", systemImage: "hifispeaker")
                Label("Background audio session enabled", systemImage: "waveform")
            }
            Section("ABOUT") {
                HStack {
                    Text("Application")
                    Spacer()
                    Text("ReChord iOS").foregroundStyle(ReChordTheme.muted)
                }
                HStack {
                    Text("Version")
                    Spacer()
                    Text("0.1.0").foregroundStyle(ReChordTheme.muted)
                }
            }
            Section {
                Text("This is the initial iOS port foundation. Advanced Android features require separate iOS implementations.")
                    .font(.footnote)
                    .foregroundStyle(ReChordTheme.muted)
            }
        }
        .scrollContentBackground(.hidden)
    }

    private var emptyLibrary: some View {
        VStack(spacing: 14) {
            Image(systemName: "waveform")
                .font(.system(size: 46, weight: .light))
                .foregroundStyle(ReChordTheme.accent)
            Text("Your music starts here")
                .font(.title3.bold())
            Text("Import audio files from the Files app to build your library.")
                .font(.subheadline)
                .foregroundStyle(ReChordTheme.muted)
                .multilineTextAlignment(.center)
            Button("IMPORT MUSIC") { showingImporter = true }
                .font(.caption.bold())
                .tracking(1)
                .foregroundStyle(.black)
                .padding(.horizontal, 22)
                .padding(.vertical, 13)
                .background(ReChordTheme.accent, in: Capsule())
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func trackRow(_ track: Track) -> some View {
        HStack(spacing: 12) {
            artwork
            Button {
                player.queue = filteredTracks
                player.play(track, from: library)
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(track.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(track.artist)
                        .font(.caption)
                        .foregroundStyle(ReChordTheme.muted)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button { library.toggleFavorite(track) } label: {
                Image(systemName: library.favoriteIDs.contains(track.id) ? "heart.fill" : "heart")
                    .foregroundStyle(library.favoriteIDs.contains(track.id) ? ReChordTheme.accent : ReChordTheme.muted)
                    .padding(8)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 5)
    }

    private var artwork: some View {
        RoundedRectangle(cornerRadius: 11)
            .fill(LinearGradient(colors: [ReChordTheme.artTop, ReChordTheme.artBottom],
                                 startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                Image(systemName: "music.note")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .frame(width: 48, height: 48)
    }

    private func miniPlayer(_ track: Track) -> some View {
        VStack(spacing: 8) {
            Rectangle().fill(ReChordTheme.line).frame(height: 1)
            HStack(spacing: 12) {
                artwork
                VStack(alignment: .leading, spacing: 3) {
                    Text(track.title).font(.subheadline.bold()).lineLimit(1)
                    Text(track.artist).font(.caption).foregroundStyle(ReChordTheme.muted)
                }
                Spacer()
                Button { player.skip(by: -15) } label: {
                    Image(systemName: "gobackward.15").font(.title3)
                }
                Button { player.togglePlayback() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title2).frame(width: 34)
                }
                Button { player.skip(by: 15) } label: {
                    Image(systemName: "goforward.15").font(.title3)
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            if player.duration > 0 {
                Slider(value: Binding(get: { player.currentTime },
                                      set: { player.seek(to: $0) }),
                       in: 0...max(player.duration, 1))
                    .tint(ReChordTheme.accent)
                    .padding(.horizontal, 18)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(ReChordTheme.panel)
    }

    private var tabBar: some View {
        HStack {
            tabButton("house.fill", title: "Home", index: 0)
            tabButton("square.grid.2x2.fill", title: "Albums", index: 1)
            tabButton("heart.fill", title: "Liked", index: 2)
            tabButton("slider.horizontal.3", title: "Settings", index: 3)
        }
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(ReChordTheme.panel)
    }

    private func tabButton(_ icon: String, title: String, index: Int) -> some View {
        Button { selectedTab = index } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 18, weight: .semibold))
                Text(title).font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(selectedTab == index ? ReChordTheme.accent : ReChordTheme.muted)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

private enum ReChordTheme {
    static let background = Color(red: 0.035, green: 0.04, blue: 0.055)
    static let panel = Color(red: 0.075, green: 0.085, blue: 0.11)
    static let accent = Color(red: 0.45, green: 0.82, blue: 0.98)
    static let muted = Color(red: 0.57, green: 0.61, blue: 0.68)
    static let line = Color.white.opacity(0.09)
    static let artTop = Color(red: 0.12, green: 0.34, blue: 0.47)
    static let artBottom = Color(red: 0.20, green: 0.13, blue: 0.36)
}
