//
//  ProfileSelectionView.swift
//  TVosMadd
//
//  Profile Selection Screen - Modern & Classy Design
//

import SwiftUI

struct ProfileSelectionView: View {
    @ObservedObject var appState: AppState
    @FocusState private var focusedProfileId: String?
    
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
            
            VStack(spacing: 80) {
                // Elegant Title
                Text("Who's Listening?")
                    .font(.system(size: 80, weight: .light, design: .default))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.8)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .tracking(2)
                    .padding(.top, 100)
                
                // Profile Grid with refined spacing
                HStack(spacing: 100) {
                    ForEach(MockData.defaultProfiles) { profile in
                        ProfileCard(profile: profile)
                            .focused($focusedProfileId, equals: profile.id)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    appState.selectUser(profile)
                                }
                            }
                            .onPlayPauseCommand {
                                if focusedProfileId == profile.id {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        appState.selectUser(profile)
                                    }
                                }
                            }
                    }
                }
                .padding(.horizontal, 120)
                
                Spacer()
            }
        }
        .onAppear {
            focusedProfileId = MockData.defaultProfiles.first?.id
        }
    }
}

struct ProfileCard: View {
    let profile: UserProfile
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 40) {
            // Modern Avatar with glassmorphism
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isFocused 
                                ? [Color.white.opacity(0.25), Color.white.opacity(0.15)]
                                : [Color.white.opacity(0.1), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 240, height: 240)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .opacity(0.3)
                    )
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: isFocused 
                                        ? [.white.opacity(0.6), .white.opacity(0.3)]
                                        : [.white.opacity(0.2), .clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: isFocused ? 3 : 1.5
                            )
                    )
                    .shadow(
                        color: isFocused ? .white.opacity(0.2) : .clear,
                        radius: isFocused ? 30 : 0
                    )
                
                Image(systemName: profile.avatar)
                    .font(.system(size: 100, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: isFocused 
                                ? [.white, .white.opacity(0.9)]
                                : [.white.opacity(0.7), .white.opacity(0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            .scaleEffect(isFocused ? 1.08 : 1.0)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isFocused)
            
            // Refined Name Typography
            Text(profile.name)
                .font(.system(size: 42, weight: .light, design: .default))
                .foregroundStyle(
                    LinearGradient(
                        colors: isFocused 
                            ? [.white, .white.opacity(0.9)]
                            : [.white.opacity(0.6), .white.opacity(0.4)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .tracking(1)
        }
        .frame(width: 320, height: 420)
        .focusable()
        .focused($isFocused)
    }
}

