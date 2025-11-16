//
//  AmbientPlayerView.swift
//  TVosMadd
//
//  Ambient Player Screen with Visual Themes
//

import SwiftUI

struct AmbientPlayerView: View {
    let book: Audiobook
    @ObservedObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var showUI: Bool = true
    @State private var uiTimer: Timer?
    @State private var progressUpdateTimer: Timer?
    @FocusState private var focusedControl: PlayerControl?
    
    enum PlayerControl: Hashable {
        case playPause, bookmark, back
    }
    
    var progressPercentage: Double {
        guard appState.playbackState.totalMinutes > 0 else { return 0 }
        return Double(appState.playbackState.progressInMinutes) / Double(appState.playbackState.totalMinutes)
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
            
            // Auto-scrolling story text (only visible when playing and UI hidden)
            if appState.playbackState.isPlaying && !showUI {
                AutoScrollingTextView(
                    fullText: book.storyText,
                    isPlaying: Binding(
                        get: { appState.playbackState.isPlaying },
                        set: { _ in }
                    )
                )
                .ignoresSafeArea()
            }
            
            // UI Overlay - Clean, organized layout
            if showUI {
                VStack(spacing: 0) {
                    // Top Bar - Clean, minimal design
                    HStack {
                        Button(action: { 
                            appState.navigateBack()
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 24, weight: .medium))
                                Text("Back")
                                    .font(.system(size: 28, weight: .medium, design: .default))
                                    .tracking(0.5)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 36)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.ultraThinMaterial)
                                    .opacity(0.85)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        Color(red: 0.15, green: 0.12, blue: 0.20).opacity(0.95),
                                                        Color(red: 0.10, green: 0.08, blue: 0.15).opacity(0.85)
                                                    ],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(.white.opacity(0.3), lineWidth: 1)
                                    )
                            )
                            .shadow(color: .black.opacity(0.5), radius: 15, x: 0, y: 6)
                        }
                        .focused($focusedControl, equals: .back)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 80)
                    .padding(.top, 70)
                    .frame(height: 150)
                    
                    Spacer()
                    
                    // Main Content Area - Clean, centered layout
                    VStack(spacing: 50) {
                        // Book Cover - Prominent, centered with image
                        BookCoverView(
                            coverUrl: book.coverUrl,
                            size: CGSize(width: 400, height: 600),
                            genre: book.genre
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(.white.opacity(0.2), lineWidth: 2)
                        )
                        .shadow(color: .black.opacity(0.8), radius: 40, x: 0, y: 20)
                        
                        // Title and Author - Clean, centered
                        VStack(spacing: 18) {
                            Text(book.title)
                                .font(.system(size: 72, weight: .light, design: .default))
                                .foregroundColor(.white)
                                .tracking(0.5)
                                .shadow(color: .black.opacity(0.8), radius: 16, x: 0, y: 8)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 100)
                            
                            HStack(spacing: 30) {
                                // Rating
                                HStack(spacing: 8) {
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(.yellow)
                                    Text(String(format: "%.1f", book.rating))
                                        .font(.system(size: 28, weight: .medium, design: .default))
                                        .foregroundColor(.white.opacity(0.9))
                                }
                                
                                // Year
                                Text("\(book.year)")
                                    .font(.system(size: 28, weight: .medium, design: .default))
                                    .foregroundColor(.white.opacity(0.8))
                                
                                // Genre
                                Text(book.genre)
                                    .font(.system(size: 28, weight: .medium, design: .default))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            
                            Text(book.author)
                                .font(.system(size: 38, weight: .light, design: .default))
                                .foregroundColor(.white.opacity(0.9))
                                .tracking(0.5)
                                .shadow(color: .black.opacity(0.7), radius: 10, x: 0, y: 5)
                        }
                        
                        // Progress Bar - Only show when playing
                        if appState.playbackState.isPlaying {
                            VStack(spacing: 14) {
                                GeometryReader { geometry in
                                    ZStack(alignment: .leading) {
                                        // Background track
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.white.opacity(0.2))
                                            .frame(height: 6)
                                        
                                        // Progress fill
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        Color(red: 0.4, green: 0.6, blue: 1.0),
                                                        Color(red: 0.2, green: 0.4, blue: 0.9)
                                                    ],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                            .frame(width: geometry.size.width * progressPercentage, height: 6)
                                    }
                                }
                                .frame(height: 6)
                                .frame(width: 800)
                                
                                HStack {
                                    Text(formatTime(appState.playbackState.progressInMinutes))
                                        .font(.system(size: 26, weight: .medium, design: .default))
                                        .foregroundColor(.white.opacity(0.9))
                                        .tracking(0.5)
                                    
                                    Spacer()
                                    
                                    Text(formatTime(appState.playbackState.totalMinutes))
                                        .font(.system(size: 26, weight: .medium, design: .default))
                                        .foregroundColor(.white.opacity(0.9))
                                        .tracking(0.5)
                                }
                                .frame(width: 800)
                            }
                            .padding(.top, 20)
                        }
                        
                        // Control Buttons - Always visible, clean layout
                        HStack(spacing: 50) {
                            // Play/Pause Button
                            PlayerControlButton(
                                icon: appState.playbackState.isPlaying ? "pause.fill" : "play.fill",
                                isFocused: focusedControl == .playPause,
                                isPlaying: appState.playbackState.isPlaying
                            ) {
                                appState.playbackState.togglePlayPause(book: book)
                                resetUITimer()
                            }
                            .focused($focusedControl, equals: .playPause)
                            .onPlayPauseCommand {
                                appState.playbackState.togglePlayPause(book: book)
                                resetUITimer()
                            }
                            
                            // Bookmark Button
                            PlayerControlButton(
                                icon: "bookmark.fill",
                                isFocused: focusedControl == .bookmark,
                                isPlaying: false
                            ) {
                                appState.addBookmark(bookId: book.id, timestamp: appState.playbackState.progressInMinutes)
                                resetUITimer()
                            }
                            .focused($focusedControl, equals: .bookmark)
                        }
                        .padding(.top, appState.playbackState.isPlaying ? 30 : 50)
                    }
                    .padding(.bottom, 120)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
        .onAppear {
            showUI = true
            resetUITimer()
            focusedControl = .playPause
            
            // Update continue listening progress periodically
            progressUpdateTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { _ in
                if appState.playbackState.isPlaying {
                    appState.updateContinueListening(
                        bookId: book.id,
                        progress: appState.playbackState.progressInMinutes
                    )
                }
            }
        }
        .onDisappear {
            uiTimer?.invalidate()
            progressUpdateTimer?.invalidate()
        }
        .onChange(of: appState.playbackState.isPlaying) { _ in
            resetUITimer()
        }
        .onTapGesture {
            showUI.toggle()
            if showUI {
                resetUITimer()
            }
        }
        .onMoveCommand { direction in
            showUI = true
            resetUITimer()
        }
        .onExitCommand {
            appState.navigateBack()
        }
        .onKeyPress(.space) {
            appState.playbackState.togglePlayPause(book: book)
            resetUITimer()
            return .handled
        }
        .onKeyPress(.init("p")) {
            appState.playbackState.togglePlayPause(book: book)
            resetUITimer()
            return .handled
        }
        .onKeyPress(.init("P")) {
            appState.playbackState.togglePlayPause(book: book)
            resetUITimer()
            return .handled
        }
        .onKeyPress(.init("b")) {
            appState.addBookmark(bookId: book.id, timestamp: appState.playbackState.progressInMinutes)
            resetUITimer()
            return .handled
        }
        .onKeyPress(.init("B")) {
            appState.addBookmark(bookId: book.id, timestamp: appState.playbackState.progressInMinutes)
            resetUITimer()
            return .handled
        }
    }
    
    private func resetUITimer() {
        uiTimer?.invalidate()
        showUI = true
        
        uiTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { _ in
            withAnimation(.easeOut(duration: 1.0)) {
                showUI = false
            }
        }
    }
    
    private func formatTime(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        return String(format: "%d:%02d", hours, mins)
    }
}

struct AmbientBackgroundView: View {
    let theme: String
    @State private var animationOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Base color based on theme
            themeColor
            
            // Animated gradient overlay
            LinearGradient(
                colors: gradientColors,
                startPoint: UnitPoint(x: 0.5 + sin(animationOffset) * 0.3, y: 0.5 + cos(animationOffset) * 0.3),
                endPoint: UnitPoint(x: 0.5 - sin(animationOffset) * 0.3, y: 0.5 - cos(animationOffset) * 0.3)
            )
            .opacity(0.6)
            
            // Pattern overlay (simulating visual theme)
            themePattern
        }
        .onAppear {
            // Animate the gradient
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                animationOffset = .pi * 2
            }
        }
    }
    
    private var themeColor: Color {
        switch theme {
        case "fireplace": return Color(red: 0.3, green: 0.1, blue: 0.05)
        case "space": return Color(red: 0.05, green: 0.05, blue: 0.15)
        case "forest": return Color(red: 0.05, green: 0.15, blue: 0.05)
        case "study": return Color(red: 0.15, green: 0.12, blue: 0.1)
        case "ocean": return Color(red: 0.05, green: 0.1, blue: 0.2)
        case "city": return Color(red: 0.1, green: 0.1, blue: 0.15)
        case "library": return Color(red: 0.12, green: 0.1, blue: 0.08)
        default: return Color.black
        }
    }
    
    private var gradientColors: [Color] {
        switch theme {
        case "fireplace":
            return [Color(red: 0.6, green: 0.2, blue: 0.1), Color(red: 0.3, green: 0.1, blue: 0.05), Color(red: 0.2, green: 0.05, blue: 0.02)]
        case "space":
            return [Color(red: 0.1, green: 0.05, blue: 0.3), Color(red: 0.05, green: 0.05, blue: 0.15), Color(red: 0.02, green: 0.02, blue: 0.1)]
        case "forest":
            return [Color(red: 0.1, green: 0.3, blue: 0.1), Color(red: 0.05, green: 0.15, blue: 0.05), Color(red: 0.02, green: 0.1, blue: 0.02)]
        case "study":
            return [Color(red: 0.3, green: 0.25, blue: 0.2), Color(red: 0.15, green: 0.12, blue: 0.1), Color(red: 0.1, green: 0.08, blue: 0.06)]
        case "ocean":
            return [Color(red: 0.1, green: 0.2, blue: 0.4), Color(red: 0.05, green: 0.1, blue: 0.2), Color(red: 0.02, green: 0.05, blue: 0.15)]
        case "city":
            return [Color(red: 0.2, green: 0.2, blue: 0.3), Color(red: 0.1, green: 0.1, blue: 0.15), Color(red: 0.05, green: 0.05, blue: 0.1)]
        case "library":
            return [Color(red: 0.25, green: 0.2, blue: 0.15), Color(red: 0.12, green: 0.1, blue: 0.08), Color(red: 0.08, green: 0.06, blue: 0.05)]
        default:
            return [Color.black, Color.gray]
        }
    }
    
    @ViewBuilder
    private var themePattern: some View {
        switch theme {
        case "fireplace":
            // Simulated fire effect with circles
            ForEach(0..<5, id: \.self) { i in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.orange.opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 50,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)
                    .offset(x: CGFloat(i * 200 - 400), y: 300)
                    .blur(radius: 30)
            }
        case "space":
            // Stars
            ForEach(0..<50, id: \.self) { i in
                Circle()
                    .fill(Color.white.opacity(0.6))
                    .frame(width: CGFloat.random(in: 2...4), height: CGFloat.random(in: 2...4))
                    .offset(
                        x: CGFloat.random(in: -1000...1000),
                        y: CGFloat.random(in: -500...500)
                    )
            }
        case "forest":
            // Tree-like vertical gradients
            ForEach(0..<8, id: \.self) { i in
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.green.opacity(0.2), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 150, height: 800)
                    .offset(x: CGFloat(i * 200 - 700))
                    .blur(radius: 20)
            }
        case "study":
            // Warm light effect
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.yellow.opacity(0.2), Color.clear],
                        center: .center,
                        startRadius: 100,
                        endRadius: 500
                    )
                )
                .frame(width: 1000, height: 1000)
                .offset(x: -200, y: -300)
                .blur(radius: 50)
        case "ocean":
            // Wave-like horizontal gradients
            ForEach(0..<5, id: \.self) { i in
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.3), Color.clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 1920, height: 200)
                    .offset(y: CGFloat(i * 200 - 400))
                    .blur(radius: 30)
            }
        case "city":
            // Building-like rectangles
            ForEach(0..<10, id: \.self) { i in
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.gray.opacity(0.3), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 100, height: CGFloat.random(in: 300...600))
                    .offset(x: CGFloat(i * 180 - 800), y: 200)
                    .blur(radius: 15)
            }
        case "library":
            // Bookshelf-like vertical lines
            ForEach(0..<12, id: \.self) { i in
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.brown.opacity(0.3), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 120, height: 800)
                    .offset(x: CGFloat(i * 150 - 825))
                    .blur(radius: 10)
            }
        default:
            EmptyView()
        }
    }
}

// MARK: - Player Control Button (Rounded & Animated)
struct PlayerControlButton: View {
    let icon: String
    let isFocused: Bool
    let isPlaying: Bool
    let action: () -> Void
    @State private var pulseScale: CGFloat = 1.0
    @FocusState private var buttonFocused: Bool
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // Glowing background circle with blue theme
                Circle()
                    .fill(
                        RadialGradient(
                            colors: isFocused 
                                ? [
                                    Color(red: 0.4, green: 0.5, blue: 0.9).opacity(0.4),
                                    Color(red: 0.3, green: 0.4, blue: 0.8).opacity(0.2),
                                    .clear
                                ]
                                : [Color(red: 0.2, green: 0.3, blue: 0.7).opacity(0.15), .clear],
                            center: .center,
                            startRadius: 30,
                            endRadius: 70
                        )
                    )
                    .frame(width: 140, height: 140)
                    .scaleEffect(pulseScale)
                    .opacity(isFocused ? 1 : 0.6)
                
                // Main button circle with blue glass effect
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isFocused 
                                ? [
                                    Color(red: 0.2, green: 0.25, blue: 0.5).opacity(0.6),
                                    Color(red: 0.1, green: 0.15, blue: 0.35).opacity(0.4)
                                ]
                                : [
                                    Color(red: 0.15, green: 0.2, blue: 0.4).opacity(0.4),
                                    Color(red: 0.08, green: 0.12, blue: 0.3).opacity(0.25)
                                ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .opacity(0.3)
                    )
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.4, green: 0.5, blue: 0.9).opacity(0.7),
                                        Color(red: 0.2, green: 0.3, blue: 0.7).opacity(0.5)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: isFocused ? 3 : 2
                            )
                    )
                    .shadow(
                        color: isFocused 
                            ? Color(red: 0.3, green: 0.4, blue: 0.8).opacity(0.5)
                            : Color(red: 0.05, green: 0.05, blue: 0.2).opacity(0.6),
                        radius: isFocused ? 30 : 15,
                        x: 0,
                        y: isFocused ? 10 : 5
                    )
                
                // Icon with blue-tinted white
                Image(systemName: icon)
                    .font(.system(size: 50, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 0.9, green: 0.92, blue: 1.0),
                                Color(red: 0.75, green: 0.8, blue: 0.95)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: Color(red: 0.05, green: 0.05, blue: 0.2).opacity(0.6), radius: 10, x: 0, y: 5)
                    .scaleEffect(isPlaying && isFocused ? 1.1 : 1.0)
            }
        }
        .scaleEffect(isFocused ? 1.15 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isFocused)
        .onChange(of: isFocused) { oldValue, newValue in
            if newValue {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    pulseScale = 1.2
                }
            } else {
                withAnimation {
                    pulseScale = 1.0
                }
            }
        }
    }
}

