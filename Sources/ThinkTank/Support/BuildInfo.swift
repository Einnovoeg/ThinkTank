import Foundation

/// Keeps release metadata in one place so the app UI, release script, and docs stay aligned.
enum BuildInfo {
    static let appName = "ThinkTank"
    static let bundleIdentifier = "com.thinktankapp.desktop"
    static let version = "1.0.0"
    static let marketingTagline = "Coordinate multiple AI services without remote API keys."
    static let buyMeACoffeeURL = URL(string: "https://buymeacoffee.com/einnovoeg")!
    static let sourceInspirationURL = URL(string: "https://github.com/linuxhsj/openclaw-zero-token")!
}
