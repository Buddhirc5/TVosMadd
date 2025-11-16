//
//  ScrollingTextView.swift
//  TVosMadd
//
//  Smooth Auto-Scrolling Text View for Story Narration
//

import SwiftUI

struct AutoScrollingTextView: View {
    let fullText: String
    @Binding var isPlaying: Bool
    @State private var scrollOffset: CGFloat = 0
    @State private var contentHeight: CGFloat = 0
    @State private var visibleHeight: CGFloat = 1080
    @State private var scrollTimer: Timer?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ScrollViewReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            // Top spacer - safe area for back button
                            Spacer()
                                .frame(height: 200)
                            
                            Text(fullText)
                                .font(.system(size: 44, weight: .light, design: .default))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [
                                            .white.opacity(0.96),
                                            .white.opacity(0.92),
                                            .white.opacity(0.88),
                                            .white.opacity(0.85)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .lineSpacing(26)
                                .tracking(1.3)
                                .padding(.horizontal, 200) // Safe margin from sides
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id("scrollStart")
                                .background(
                                    GeometryReader { textGeometry in
                                        Color.clear
                                            .onAppear {
                                                DispatchQueue.main.async {
                                                    contentHeight = textGeometry.size.height + 850 // Add spacer heights
                                                }
                                            }
                                            .onChange(of: textGeometry.size.height) { oldValue, newValue in
                                                DispatchQueue.main.async {
                                                    contentHeight = newValue + 850
                                                }
                                            }
                                    }
                                )
                            
                            // Bottom spacer - safe area for controls
                            Spacer()
                                .frame(height: 650)
                        }
                    }
                    .onAppear {
                        visibleHeight = geometry.size.height
                        if isPlaying {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                startSmoothScroll(proxy: proxy)
                            }
                        }
                    }
                    .onDisappear {
                        stopScroll()
                    }
                    .onChange(of: geometry.size.height) { oldValue, newValue in
                        visibleHeight = newValue
                    }
                    .onChange(of: isPlaying) { oldValue, playing in
                        if playing {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                startSmoothScroll(proxy: proxy)
                            }
                        } else {
                            stopScroll()
                        }
                    }
                }
            }
        }
    }
    
    private func startSmoothScroll(proxy: ScrollViewProxy) {
        stopScroll()
        
        // Reset scroll position
        scrollOffset = 0
        
        // Smooth scrolling: ~35 pixels per second (slightly faster, still readable)
        let scrollSpeed: CGFloat = 0.65 // pixels per update at ~24fps
        
        scrollTimer = Timer.scheduledTimer(withTimeInterval: 0.042, repeats: true) { timer in
            // Check if still playing
            guard isPlaying else {
                timer.invalidate()
                scrollTimer = nil
                return
            }
            
            // Calculate max scroll position
            let maxScroll = max(0, contentHeight - visibleHeight + 100)
            
            if scrollOffset < maxScroll {
                scrollOffset += scrollSpeed
                
                // Smooth scroll update
                let progress = min(1.0, max(0.0, scrollOffset / max(maxScroll, 1)))
                let anchorY = progress
                
                DispatchQueue.main.async {
                    withAnimation(.linear(duration: 0.042)) {
                        proxy.scrollTo("scrollStart", anchor: UnitPoint(x: 0, y: anchorY))
                    }
                }
            } else {
                // Reached the end, reset to top for continuous loop
                scrollOffset = 0
                DispatchQueue.main.async {
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo("scrollStart", anchor: .top)
                    }
                }
            }
        }
        
        // Make sure timer runs on main thread
        RunLoop.main.add(scrollTimer!, forMode: .common)
    }
    
    private func stopScroll() {
        scrollTimer?.invalidate()
        scrollTimer = nil
    }
}
