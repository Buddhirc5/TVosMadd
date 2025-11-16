//
//  ImageLoader.swift
//  TVosMadd
//
//  Image Loading with Beautiful Offline Placeholders
//

import SwiftUI

struct BookCoverView: View {
    let coverUrl: String
    let size: CGSize
    let genre: String
    @State private var imageLoaded = false
    @State private var imageError = false
    
    var genreGradient: [Color] {
        switch genre.lowercased() {
        case "sci-fi", "science fiction":
            return [Color(red: 0.15, green: 0.1, blue: 0.3), Color(red: 0.25, green: 0.15, blue: 0.35), Color(red: 0.15, green: 0.1, blue: 0.3)]
        case "mystery":
            return [Color(red: 0.25, green: 0.1, blue: 0.15), Color(red: 0.3, green: 0.15, blue: 0.2), Color(red: 0.25, green: 0.1, blue: 0.15)]
        case "fantasy":
            return [Color(red: 0.1, green: 0.2, blue: 0.15), Color(red: 0.15, green: 0.25, blue: 0.2), Color(red: 0.1, green: 0.2, blue: 0.15)]
        case "non-fiction":
            return [Color(red: 0.2, green: 0.18, blue: 0.15), Color(red: 0.25, green: 0.22, blue: 0.18), Color(red: 0.2, green: 0.18, blue: 0.15)]
        default:
            return [Color(red: 0.15, green: 0.1, blue: 0.2), Color(red: 0.2, green: 0.15, blue: 0.25), Color(red: 0.15, green: 0.1, blue: 0.2)]
        }
    }
    
    var body: some View {
        Group {
            if imageError {
                // Beautiful genre-based placeholder
                ZStack {
                    LinearGradient(
                        colors: genreGradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    
                    VStack(spacing: 16) {
                        Image(systemName: iconForGenre)
                            .font(.system(size: min(size.width, size.height) * 0.25, weight: .light))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white.opacity(0.5), .white.opacity(0.3)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                        
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: min(size.width, size.height) * 0.15, weight: .ultraLight))
                            .foregroundColor(.white.opacity(0.3))
                    }
                }
                .frame(width: size.width, height: size.height)
            } else {
                AsyncImage(url: URL(string: coverUrl)) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            LinearGradient(
                                colors: genreGradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            ProgressView()
                                .tint(.white.opacity(0.6))
                                .scaleEffect(1.5)
                        }
                        .frame(width: size.width, height: size.height)
                    case .success(let image):
                        image
                            .resizable()
                            // Preserve a clean 2:3 book cover ratio so artwork is never oddly cropped
                            .aspectRatio(2.0 / 3.0, contentMode: .fit)
                            .frame(width: size.width, height: size.height)
                            .clipped()
                            .transition(.opacity.combined(with: .scale(scale: 0.97)))
                            .onAppear {
                                withAnimation(.easeIn(duration: 0.25)) {
                                    imageLoaded = true
                                }
                            }
                    case .failure:
                        ZStack {
                            LinearGradient(
                                colors: genreGradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            VStack(spacing: 16) {
                                Image(systemName: iconForGenre)
                                    .font(.system(size: min(size.width, size.height) * 0.25, weight: .light))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.white.opacity(0.5), .white.opacity(0.3)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                Image(systemName: "book.closed.fill")
                                    .font(.system(size: min(size.width, size.height) * 0.15, weight: .ultraLight))
                                    .foregroundColor(.white.opacity(0.3))
                            }
                        }
                        .frame(width: size.width, height: size.height)
                        .onAppear {
                            imageError = true
                        }
                    @unknown default:
                        EmptyView()
                    }
                }
                .onAppear {
                    // Set timeout for offline detection
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        if !imageLoaded && !imageError {
                            imageError = true
                        }
                    }
                }
            }
        }
    }
    
    private var iconForGenre: String {
        switch genre.lowercased() {
        case "sci-fi", "science fiction":
            return "sparkles"
        case "mystery":
            return "magnifyingglass"
        case "fantasy":
            return "wand.and.stars"
        case "non-fiction":
            return "book.pages"
        default:
            return "book.closed"
        }
    }
}

