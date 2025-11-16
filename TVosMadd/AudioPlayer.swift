//
//  AudioPlayer.swift
//  TVosMadd
//
//  Audio Playback Manager
//

import Foundation
import AVFoundation

class AudioPlaybackManager: ObservableObject {
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    
    private var audioPlayer: AVAudioPlayer?
    private var timer: Timer?
    
    func loadBook(_ book: Audiobook) {
        // Simulate loading audio - in production this would load actual audio files
        duration = TimeInterval(book.durationMinutes * 60)
        currentTime = 0
        stop()
        
        // In production, load actual audio file from URL:
        // if let audioUrl = URL(string: book.audioUrl) {
        //     do {
        //         audioPlayer = try AVAudioPlayer(contentsOf: audioUrl)
        //         audioPlayer?.prepareToPlay()
        //         duration = audioPlayer?.duration
        //     } catch {
        //         print("Error loading audio: \(error)")
        //     }
        // }
    }
    
    func play() {
        isPlaying = true
        audioPlayer?.play()
        startTimer()
    }
    
    func pause() {
        isPlaying = false
        audioPlayer?.pause()
        stopTimer()
    }
    
    func stop() {
        isPlaying = false
        currentTime = 0
        audioPlayer?.stop()
        stopTimer()
    }
    
    func seek(to time: TimeInterval) {
        currentTime = min(max(0, time), duration)
        audioPlayer?.currentTime = currentTime
    }
    
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, self.isPlaying else { return }
            // Use actual audio player time if available, otherwise simulate
            if let player = self.audioPlayer, player.isPlaying {
                self.currentTime = player.currentTime
            } else if self.currentTime < self.duration {
                self.currentTime += 0.1
            }
            
            if self.currentTime >= self.duration {
                self.stop()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    deinit {
        stopTimer()
        audioPlayer?.stop()
    }
}

