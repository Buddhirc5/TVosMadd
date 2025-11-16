//
//  BookDetailsView.swift
//  TVosMadd
//
//  Book Details Screen - Modern & Classy Design
//

import SwiftUI

struct BookDetailsView: View {
    let book: Audiobook
    @ObservedObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @FocusState private var focusedButton: DetailButton?
    
    enum DetailButton: Hashable {
        case play, resume, addToLibrary, removeFromLibrary
    }
    
    var isInLibrary: Bool {
        appState.currentUser?.myLibrary.contains(book.id) ?? false
    }
    
    var canResume: Bool {
        if let user = appState.currentUser,
           let continueListening = user.continueListening,
           continueListening.bookId == book.id {
            return true
        }
        return false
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
            
            ScrollView {
                HStack(spacing: 70) {
                    // Cover with refined styling
                    BookCoverView(
                        coverUrl: book.coverUrl,
                        size: CGSize(width: 560, height: 840),
                        genre: book.genre
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 28))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.2), .white.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: .black.opacity(0.4), radius: 30, x: 0, y: 15)
                    
                    // Details Panel with glassmorphism
                    VStack(alignment: .leading, spacing: 45) {
                        Text(book.title)
                            .font(.system(size: 76, weight: .light, design: .default))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .white.opacity(0.9)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .tracking(0.5)
                            .lineLimit(3)
                        
                        Text(book.author)
                            .font(.system(size: 44, weight: .light, design: .default))
                            .foregroundColor(.white.opacity(0.7))
                            .tracking(0.5)
                        
                        // Refined Genre Badge
                        Text(book.genre)
                            .font(.system(size: 28, weight: .light, design: .default))
                            .foregroundColor(.white.opacity(0.9))
                            .tracking(1)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 16)
                            .background(
                                Capsule()
                                    .fill(.ultraThinMaterial)
                                    .opacity(0.5)
                                    .background(
                                        Capsule()
                                            .fill(
                                                LinearGradient(
                                                    colors: [.white.opacity(0.15), .white.opacity(0.08)],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                    )
                                    .overlay(
                                        Capsule()
                                            .stroke(.white.opacity(0.2), lineWidth: 1)
                                    )
                            )
                        
                        // Duration
                        Text("Duration: \(formatTime(book.durationMinutes))")
                            .font(.system(size: 32, weight: .light, design: .default))
                            .foregroundColor(.white.opacity(0.6))
                            .tracking(0.5)
                        
                        Divider()
                            .background(
                                LinearGradient(
                                    colors: [.white.opacity(0.2), .white.opacity(0.05)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .padding(.vertical, 10)
                        
                        // Summary
                        Text("Summary")
                            .font(.system(size: 36, weight: .light, design: .default))
                            .foregroundColor(.white.opacity(0.9))
                            .tracking(0.5)
                        
                        Text(book.summary)
                            .font(.system(size: 30, weight: .light, design: .default))
                            .foregroundColor(.white.opacity(0.7))
                            .lineSpacing(10)
                            .tracking(0.3)
                        
                        Spacer()
                        
                        // Refined Action Buttons
                        HStack(spacing: 50) {
                            if canResume {
                                DetailButtonView(
                                    title: "Resume",
                                    icon: "play.fill",
                                    buttonType: .resume
                                )
                                .focused($focusedButton, equals: .resume)
                                .onTapGesture {
                                    if let continueListening = appState.currentUser?.continueListening,
                                       continueListening.bookId == book.id {
                                        appState.playbackState.togglePlayPause(book: book, fromProgress: continueListening.progressInMinutes)
                                    } else {
                                        appState.playbackState.startPlayback(book: book)
                                        appState.updateContinueListening(bookId: book.id, progress: 0)
                                    }
                                    appState.updateContinueListening(bookId: book.id, progress: appState.playbackState.progressInMinutes)
                                    appState.navigationPath.append(NavigationDestination.player(book))
                                }
                                .onPlayPauseCommand {
                                    if focusedButton == .resume {
                                        if let continueListening = appState.currentUser?.continueListening,
                                           continueListening.bookId == book.id {
                                            appState.playbackState.togglePlayPause(book: book, fromProgress: continueListening.progressInMinutes)
                                        } else {
                                            appState.playbackState.togglePlayPause(book: book)
                                        }
                                        appState.updateContinueListening(bookId: book.id, progress: appState.playbackState.progressInMinutes)
                                        appState.navigationPath.append(NavigationDestination.player(book))
                                    }
                                }
                            } else {
                                DetailButtonView(
                                    title: "Play",
                                    icon: "play.fill",
                                    buttonType: .play
                                )
                                .focused($focusedButton, equals: .play)
                                .onTapGesture {
                                    appState.playbackState.startPlayback(book: book)
                                    appState.updateContinueListening(bookId: book.id, progress: 0)
                                    appState.navigationPath.append(NavigationDestination.player(book))
                                }
                                .onPlayPauseCommand {
                                    if focusedButton == .play {
                                        appState.playbackState.startPlayback(book: book)
                                        appState.updateContinueListening(bookId: book.id, progress: 0)
                                        appState.navigationPath.append(NavigationDestination.player(book))
                                    }
                                }
                            }
                            
                            if isInLibrary {
                                DetailButtonView(
                                    title: "Remove from Library",
                                    icon: "minus.circle.fill",
                                    buttonType: .removeFromLibrary
                                )
                                .focused($focusedButton, equals: .removeFromLibrary)
                                .onTapGesture {
                                    appState.removeFromLibrary(bookId: book.id)
                                }
                            } else {
                                DetailButtonView(
                                    title: "Add to Library",
                                    icon: "plus.circle.fill",
                                    buttonType: .addToLibrary
                                )
                                .focused($focusedButton, equals: .addToLibrary)
                                .onTapGesture {
                                    appState.addToLibrary(bookId: book.id)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.trailing, 120)
                }
                .padding(.horizontal, 120)
                .padding(.vertical, 70)
            }
        }
        .onAppear {
            focusedButton = canResume ? .resume : .play
        }
        .onExitCommand {
            // If presented via fullScreenCover, dismiss. Otherwise navigate back.
            if appState.navigationPath.isEmpty {
                dismiss()
            } else {
                appState.navigateBack()
            }
        }
    }
    
    private func formatTime(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        return "\(hours)h \(mins)m"
    }
}

struct DetailButtonView: View {
    let title: String
    let icon: String
    let buttonType: BookDetailsView.DetailButton
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(spacing: 24) {
            Image(systemName: icon)
                .font(.system(size: 28, weight: .light))
            
            Text(title)
                .font(.system(size: 32, weight: .light, design: .default))
                .tracking(0.5)
        }
        .foregroundStyle(
            isFocused 
                ? LinearGradient(colors: [.black, .black.opacity(0.9)], startPoint: .leading, endPoint: .trailing)
                : LinearGradient(colors: [.white, .white.opacity(0.9)], startPoint: .leading, endPoint: .trailing)
        )
        .padding(.horizontal, 56)
        .padding(.vertical, 28)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .opacity(isFocused ? 0.8 : 0.4)
                .background(
                    Capsule()
                        .fill(
                            isFocused
                                ? LinearGradient(
                                    colors: [.white, .white.opacity(0.95)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(
                                    colors: [.white.opacity(0.15), .white.opacity(0.08)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                        )
                )
                .overlay(
                    Capsule()
                        .stroke(
                            LinearGradient(
                                colors: isFocused 
                                    ? [.white.opacity(0.7), .white.opacity(0.5)]
                                    : [.white.opacity(0.3), .white.opacity(0.15)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isFocused ? 3 : 1.5
                        )
                )
        )
        .shadow(
            color: isFocused ? .white.opacity(0.4) : .black.opacity(0.2),
            radius: isFocused ? 30 : 18,
            x: 0,
            y: isFocused ? 12 : 6
        )
        .scaleEffect(isFocused ? 1.08 : 1.0)
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isFocused)
        .focusable()
        .focused($isFocused)
    }
}
