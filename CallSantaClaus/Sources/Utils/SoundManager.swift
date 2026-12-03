import Foundation
import AVFoundation
import AudioToolbox

final class SoundManager: NSObject, AVAudioPlayerDelegate {
    static let shared = SoundManager()

    private var ringtonePlayer: AVAudioPlayer?
    private var voicePlayer: AVAudioPlayer?
    private var vibrationTimer: Timer?
    private var voiceCompletion: (() -> Void)?

    private override init() {
        super.init()
    }

    private func configureAudioSession(speakerOn: Bool) {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true)
            try session.overrideOutputAudioPort(speakerOn ? .speaker : .none)
        } catch {
            print("AudioSession error: \(error)")
        }
    }

    func setSpeaker(enabled: Bool) {
        configureAudioSession(speakerOn: enabled)
    }

    func startRingtoneAndVibration() {
        stopRingtoneAndVibration()
        configureAudioSession(speakerOn: true)

        if let url = Bundle.main.url(forResource: "santa_ringtone", withExtension: "wav") {
            do {
                ringtonePlayer = try AVAudioPlayer(contentsOf: url)
                ringtonePlayer?.numberOfLoops = -1
                ringtonePlayer?.prepareToPlay()
                ringtonePlayer?.play()
            } catch {
                print("Ringtone playback error: \(error)")
            }
        }

        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        vibrationTimer = Timer.scheduledTimer(withTimeInterval: 1.8, repeats: true) { _ in
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        }
    }

    func stopRingtoneAndVibration() {
        ringtonePlayer?.stop()
        ringtonePlayer = nil
        vibrationTimer?.invalidate()
        vibrationTimer = nil
    }

    func playSantaGreeting(speakerOn: Bool = true, onComplete: (() -> Void)? = nil) {
        stopSantaGreeting()
        configureAudioSession(speakerOn: speakerOn)
        voiceCompletion = onComplete

        if let url = Bundle.main.url(forResource: "santa_greeting", withExtension: "wav") {
            do {
                voicePlayer = try AVAudioPlayer(contentsOf: url)
                voicePlayer?.delegate = self
                voicePlayer?.prepareToPlay()
                voicePlayer?.play()
            } catch {
                print("Voice playback error: \(error)")
            }
        }
    }

    func stopSantaGreeting() {
        voicePlayer?.stop()
        voicePlayer = nil
        voiceCompletion = nil
    }

    func releaseAll() {
        stopRingtoneAndVibration()
        stopSantaGreeting()
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if player == voicePlayer {
            voiceCompletion?()
            voiceCompletion = nil
        }
    }
}
