//
//  ContentView.swift
//  TVosMadd
//
//  The Living Room Library - Main Content View with Navigation
//

import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()
    
    var body: some View {
        NavigationStack(path: $appState.navigationPath) {
            Group {
                if appState.currentUser == nil {
                    ProfileSelectionView(appState: appState)
                        .navigationDestination(for: NavigationDestination.self) { destination in
                            switch destination {
                            case .home:
                                HomeView(appState: appState)
                            case .bookDetails(let book):
                                BookDetailsView(book: book, appState: appState)
                            case .player(let book):
                                AmbientPlayerView(book: book, appState: appState)
                            }
                        }
                } else {
                    HomeView(appState: appState)
                        .navigationDestination(for: NavigationDestination.self) { destination in
                            switch destination {
                            case .home:
                                HomeView(appState: appState)
                            case .bookDetails(let book):
                                BookDetailsView(book: book, appState: appState)
                            case .player(let book):
                                AmbientPlayerView(book: book, appState: appState)
                            }
                        }
                }
            }
        }
        .environmentObject(appState)
    }
}

enum NavigationDestination: Hashable {
    case home
    case bookDetails(Audiobook)
    case player(Audiobook)
    
    func hash(into hasher: inout Hasher) {
        switch self {
        case .home:
            hasher.combine("home")
        case .bookDetails(let book):
            hasher.combine("bookDetails")
            hasher.combine(book.id)
        case .player(let book):
            hasher.combine("player")
            hasher.combine(book.id)
        }
    }
    
    static func == (lhs: NavigationDestination, rhs: NavigationDestination) -> Bool {
        switch (lhs, rhs) {
        case (.home, .home):
            return true
        case (.bookDetails(let lhsBook), .bookDetails(let rhsBook)):
            return lhsBook.id == rhsBook.id
        case (.player(let lhsBook), .player(let rhsBook)):
            return lhsBook.id == rhsBook.id
        default:
            return false
        }
    }
}

#Preview {
    ContentView()
}
