//
//  HomeView.swift
//  TVosMadd
//
//  Home Screen - Netflix-Style Design for Audiobooks
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var appState: AppState
    @FocusState private var focusedSection: HomeSection?
    @State private var heroBook: Audiobook?
    @State private var selectedBook: Audiobook?
    
    enum HomeSection: Hashable {
        case hero
        case continueListening
        case myLibrary
        case trending
        case genre(String)
    }
    
    var body: some View {
        ZStack {
            // Dark purple/black gradient background matching reference
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.03, blue: 0.08),
                    Color(red: 0.06, green: 0.04, blue: 0.10),
                    Color(red: 0.05, green: 0.03, blue: 0.09),
                    Color(red: 0.07, green: 0.05, blue: 0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Netflix-Style Hero Section
                    if let heroBook = heroBook ?? (appState.currentUser?.continueListening.flatMap { continueListening in
                        appState.allBooks.first { $0.id == continueListening.bookId } 
                    }) {
                        HeroSectionView(book: heroBook, appState: appState)
                            .frame(height: 900)
                            .padding(.bottom, 60)
                            .focused($focusedSection, equals: .hero)
                            .onTapGesture {
                                selectedBook = heroBook
                            }
                            .onPlayPauseCommand {
                                if focusedSection == .hero {
                                    if let continueListening = appState.currentUser?.continueListening,
                                       continueListening.bookId == heroBook.id {
                                        appState.playbackState.togglePlayPause(book: heroBook, fromProgress: continueListening.progressInMinutes)
                                    } else {
                                        appState.playbackState.startPlayback(book: heroBook)
                                        appState.updateContinueListening(bookId: heroBook.id, progress: 0)
                                    }
                                    appState.navigationPath.append(NavigationDestination.player(heroBook))
                                }
                            }
                    }
                    
                    // Welcome Header (if no hero)
                    if heroBook == nil {
                        if let user = appState.currentUser {
                            Text("Welcome back, \(user.name)")
                                .font(.system(size: 70, weight: .ultraLight, design: .default))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, .white.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .tracking(2)
                                .padding(.horizontal, 120)
                                .padding(.top, 80)
                                .padding(.bottom, 60)
                        }
                    }
                    
                    // Continue Listening Section
                    if let user = appState.currentUser,
                       let continueListening = user.continueListening,
                       let book = appState.allBooks.first(where: { $0.id == continueListening.bookId }),
                       heroBook?.id != book.id {
                        VStack(alignment: .leading, spacing: 35) {
                            Text("Continue Listening")
                                .font(.system(size: 46, weight: .light, design: .default))
                                .foregroundColor(.white.opacity(0.95))
                                .tracking(1.5)
                                .padding(.horizontal, 120)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 50) {
                                    ContinueListeningCard(book: book, progress: continueListening.progressInMinutes)
                                        .frame(width: 1400)
                                        .focused($focusedSection, equals: .continueListening)
                                        .onTapGesture {
                                            selectedBook = book
                                        }
                                        .onPlayPauseCommand {
                                            if focusedSection == .continueListening {
                                                appState.playbackState.togglePlayPause(book: book, fromProgress: continueListening.progressInMinutes)
                                                appState.updateContinueListening(bookId: book.id, progress: appState.playbackState.progressInMinutes)
                                                appState.navigationPath.append(NavigationDestination.player(book))
                                            }
                                        }
                                }
                                .padding(.horizontal, 120)
                            }
                        }
                        .padding(.bottom, 70)
                    }
                    
                    // Trending Now Section
                    VStack(alignment: .leading, spacing: 35) {
                        Text("Trending Now")
                            .font(.system(size: 46, weight: .light, design: .default))
                            .foregroundColor(.white.opacity(0.95))
                            .tracking(1.5)
                            .padding(.horizontal, 120)
                        
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 50) {
                                    ForEach(appState.allBooks.prefix(10)) { book in
                                        BookCard(book: book, size: .medium)
                                            .onTapGesture {
                                                selectedBook = book
                                            }
                                    }
                                }
                                .padding(.horizontal, 120)
                            }
                            .focused($focusedSection, equals: .trending)
                    }
                    .padding(.bottom, 70)
                    
                    // My Library Section
                    if let user = appState.currentUser, !user.myLibrary.isEmpty {
                        VStack(alignment: .leading, spacing: 35) {
                            Text("My Library")
                                .font(.system(size: 46, weight: .light, design: .default))
                                .foregroundColor(.white.opacity(0.95))
                                .tracking(1.5)
                                .padding(.horizontal, 120)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 50) {
                                    ForEach(appState.allBooks.filter { user.myLibrary.contains($0.id) }) { book in
                                        BookCard(book: book, size: .medium)
                                            .onTapGesture {
                                                selectedBook = book
                                            }
                                    }
                                }
                                .padding(.horizontal, 120)
                            }
                            .focused($focusedSection, equals: .myLibrary)
                        }
                        .padding(.bottom, 70)
                    }
                    
                    // Browse by Genre (Netflix-style rows)
                    let genres = Array(Set(appState.allBooks.map { $0.genre })).sorted()
                    ForEach(genres, id: \.self) { genre in
                        VStack(alignment: .leading, spacing: 35) {
                            Text(genre)
                                .font(.system(size: 46, weight: .light, design: .default))
                                .foregroundColor(.white.opacity(0.95))
                                .tracking(1.5)
                                .padding(.horizontal, 120)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 50) {
                                    ForEach(appState.allBooks.filter { $0.genre == genre }) { book in
                                        BookCard(book: book, size: .medium)
                                            .onTapGesture {
                                                selectedBook = book
                                            }
                                    }
                                }
                                .padding(.horizontal, 120)
                            }
                            .focused($focusedSection, equals: .genre(genre))
                        }
                        .padding(.bottom, 70)
                    }
                    
                    Spacer(minLength: 150)
                }
            }
        }
        .onAppear {
            // Set hero book
            if let continueListening = appState.currentUser?.continueListening,
               let book = appState.allBooks.first(where: { $0.id == continueListening.bookId }) {
                heroBook = book
            } else {
                heroBook = appState.allBooks.randomElement()
            }
            focusedSection = .hero
        }
        .onChange(of: selectedBook) { oldValue, newValue in
            if let book = newValue {
                appState.navigationPath.append(NavigationDestination.bookDetails(book))
                // Clear selectedBook to avoid duplicate navigation
                DispatchQueue.main.async {
                    selectedBook = nil
                }
            }
        }
    }
}

// MARK: - Hero Section (Netflix-style)
struct HeroSectionView: View {
    let book: Audiobook
    @ObservedObject var appState: AppState
    @FocusState private var isFocused: Bool
    @State private var showDetails = false
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background: soft gradient with a large, blurred cover echo to avoid harsh cropping
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.03, blue: 0.08),
                    Color(red: 0.06, green: 0.04, blue: 0.10),
                    Color(red: 0.05, green: 0.03, blue: 0.09),
                    Color(red: 0.07, green: 0.05, blue: 0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Large, blurred cover silhouette for ambience
            BookCoverView(
                coverUrl: book.coverUrl,
                size: CGSize(width: 1400, height: 840),
                genre: book.genre
            )
            .blur(radius: 40)
            .opacity(0.35)
            .offset(x: 260, y: -40)
            
            // Gradient overlay to keep text readable
            LinearGradient(
                colors: [
                    Color.black.opacity(0.75),
                    Color.black.opacity(0.5),
                    Color.clear
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            
            // Content Overlay
            VStack(alignment: .leading, spacing: 40) {
                Spacer()
                
                // Book Info
                VStack(alignment: .leading, spacing: 30) {
                    Text(book.title)
                        .font(.system(size: 100, weight: .ultraLight, design: .default))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .white.opacity(0.95)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .tracking(1)
                        .shadow(color: .black.opacity(0.7), radius: 20, x: 0, y: 10)
                        .lineLimit(2)
                    
                    HStack(spacing: 40) {
                        // Rating
                        HStack(spacing: 12) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.yellow)
                            Text(String(format: "%.1f", book.rating))
                                .font(.system(size: 36, weight: .light))
                                .foregroundColor(.white)
                        }
                        
                        // Year
                        Text("\(book.year)")
                            .font(.system(size: 36, weight: .light))
                            .foregroundColor(.white.opacity(0.8))
                        
                        // Genre
                        Text(book.genre)
                            .font(.system(size: 36, weight: .light))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.top, 10)
                    
                    Text(book.summary)
                        .font(.system(size: 38, weight: .light, design: .default))
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(4)
                        .lineSpacing(8)
                        .tracking(0.5)
                        .frame(maxWidth: 900)
                        .padding(.top, 20)
                    
                    // Action Buttons
                    HStack(spacing: 40) {
                        Button(action: {
                            if let continueListening = appState.currentUser?.continueListening,
                               continueListening.bookId == book.id {
                                appState.playbackState.togglePlayPause(book: book, fromProgress: continueListening.progressInMinutes)
                            } else {
                                appState.playbackState.startPlayback(book: book)
                                appState.updateContinueListening(bookId: book.id, progress: 0)
                            }
                            appState.navigationPath.append(NavigationDestination.player(book))
                        }) {
                            HStack(spacing: 24) {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 36, weight: .light))
                                Text(appState.currentUser?.continueListening?.bookId == book.id ? "Resume" : "Play")
                                    .font(.system(size: 42, weight: .light, design: .default))
                                    .tracking(1)
                            }
                            .foregroundColor(.black)
                            .padding(.horizontal, 60)
                            .padding(.vertical, 32)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [.white, .white.opacity(0.95)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                            .shadow(color: .black.opacity(0.3), radius: 15, x: 0, y: 8)
                            .scaleEffect(isFocused ? 1.05 : 1.0)
                            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isFocused)
                        }
                        .focused($isFocused, equals: true)
                        
                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                showDetails = true
                            }
                        }) {
                            HStack(spacing: 24) {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 36, weight: .light))
                                Text("More Info")
                                    .font(.system(size: 42, weight: .light, design: .default))
                                    .tracking(1)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 60)
                            .padding(.vertical, 32)
                            .background(
                                Capsule()
                                    .fill(.white.opacity(0.2))
                                    .overlay(
                                        Capsule()
                                            .stroke(.white.opacity(0.5), lineWidth: 2)
                                    )
                            )
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        }
                    }
                    .padding(.top, 40)
                }
                .padding(.horizontal, 120)
                .padding(.bottom, 120)
            }
        }
        .frame(height: 900)
        .focusable()
        .focused($isFocused)
        .fullScreenCover(isPresented: $showDetails) {
            BookDetailsView(book: book, appState: appState)
        }
    }
}

// MARK: - Continue Listening Card
struct ContinueListeningCard: View {
    let book: Audiobook
    let progress: Int
    @FocusState private var isFocused: Bool
    
    var progressPercentage: Double {
        guard book.durationMinutes > 0 else { return 0 }
        return Double(progress) / Double(book.durationMinutes)
    }
    
    var body: some View {
        HStack(spacing: 60) {
            BookCoverView(
                coverUrl: book.coverUrl,
                size: CGSize(width: 360, height: 540),
                genre: book.genre
            )
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        LinearGradient(
                            colors: isFocused 
                                ? [.white.opacity(0.5), .white.opacity(0.3)]
                                : [.white.opacity(0.2), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isFocused ? 3 : 1.5
                    )
            )
            .shadow(
                color: isFocused ? .white.opacity(0.2) : .black.opacity(0.4),
                radius: isFocused ? 50 : 25,
                x: 0,
                y: isFocused ? 15 : 8
            )
            .scaleEffect(isFocused ? 1.05 : 1.0)
            .animation(.spring(response: 0.4, dampingFraction: 0.75), value: isFocused)
            
            VStack(alignment: .leading, spacing: 40) {
                Text(book.title)
                    .font(.system(size: 70, weight: .ultraLight, design: .default))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.9)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .tracking(0.5)
                    .lineLimit(2)
                
                Text(book.author)
                    .font(.system(size: 42, weight: .light, design: .default))
                    .foregroundColor(.white.opacity(0.7))
                    .tracking(0.5)
                
                VStack(alignment: .leading, spacing: 20) {
                    Text("Continue from where you left off")
                        .font(.system(size: 32, weight: .light, design: .default))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(0.5)
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color.white.opacity(0.2))
                                .frame(height: 8)
                            
                            RoundedRectangle(cornerRadius: 5)
                                .fill(
                                    LinearGradient(
                                        colors: [.white.opacity(0.95), .white.opacity(0.85)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * progressPercentage, height: 8)
                                .shadow(color: .white.opacity(0.5), radius: 12, x: 0, y: 0)
                        }
                    }
                    .frame(height: 8)
                    
                    Text("\(formatTime(progress)) / \(formatTime(book.durationMinutes))")
                        .font(.system(size: 28, weight: .light, design: .default))
                        .foregroundColor(.white.opacity(0.5))
                        .tracking(0.5)
                }
                .padding(.top, 30)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(60)
        .background(
            RoundedRectangle(cornerRadius: 36)
                .fill(.ultraThinMaterial)
                .opacity(0.4)
                .background(
                    RoundedRectangle(cornerRadius: 36)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.1),
                                    Color.white.opacity(0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 36)
                        .stroke(
                            LinearGradient(
                                colors: isFocused 
                                    ? [.white.opacity(0.4), .white.opacity(0.2)]
                                    : [.white.opacity(0.15), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isFocused ? 2.5 : 1
                        )
                )
        )
        .shadow(
            color: isFocused ? .white.opacity(0.15) : .black.opacity(0.3),
            radius: isFocused ? 60 : 35,
            x: 0,
            y: isFocused ? 20 : 10
        )
        .focusable()
        .focused($isFocused)
    }
    
    private func formatTime(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        return "\(hours)h \(mins)m"
    }
}

// MARK: - Book Card
struct BookCard: View {
    let book: Audiobook
    let size: CardSize
    @FocusState private var isFocused: Bool
    
    enum CardSize {
        case small, medium, large
        
        var dimensions: (width: CGFloat, height: CGFloat) {
            switch self {
            case .small: return (240, 360)   // 2:3 ratio
            case .medium: return (300, 450)  // 2:3 ratio, slightly slimmer
            case .large: return (360, 540)   // 2:3 ratio
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            BookCoverView(
                coverUrl: book.coverUrl,
                size: CGSize(width: size.dimensions.width, height: size.dimensions.height),
                genre: book.genre
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            colors: isFocused 
                                ? [.white.opacity(0.7), .white.opacity(0.5)]
                                : [.white.opacity(0.25), .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isFocused ? 4 : 2
                    )
            )
            .shadow(
                color: isFocused ? .white.opacity(0.4) : .black.opacity(0.5),
                radius: isFocused ? 50 : 25,
                x: 0,
                y: isFocused ? 20 : 10
            )
            .scaleEffect(isFocused ? 1.15 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isFocused)
        }
        .focusable()
        .focused($isFocused)
    }
}
