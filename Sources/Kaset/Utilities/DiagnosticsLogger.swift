import Foundation
import os

enum DiagnosticsLogger {
    static let auth = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Auth")

    static let api = Logger(subsystem: "io.github.abdullah1kh.noir", category: "API")

    static let webKit = Logger(subsystem: "io.github.abdullah1kh.noir", category: "WebKit")

    static let player = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Player")

    static let ui = Logger(subsystem: "io.github.abdullah1kh.noir", category: "UI")

    static let notification = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Notification")

    static let ai = Logger(subsystem: "io.github.abdullah1kh.noir", category: "AI")

    static let haptic = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Haptic")

    static let network = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Network")

    static let updater = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Updater")

    static let app = Logger(subsystem: "io.github.abdullah1kh.noir", category: "App")

    static let scripting = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Scripting")

    static let appIntents = Logger(subsystem: "io.github.abdullah1kh.noir", category: "AppIntents")

    static let airplay = Logger(subsystem: "io.github.abdullah1kh.noir", category: "AirPlay")

    static let scrobbling = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Scrobbling")

    static let extensions = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Extensions")

    static let history = Logger(subsystem: "io.github.abdullah1kh.noir", category: "History")

    static let equalizer = Logger(subsystem: "io.github.abdullah1kh.noir", category: "Equalizer")
}
