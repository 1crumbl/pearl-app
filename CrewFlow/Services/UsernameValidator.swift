import Foundation

struct UsernameValidator {
    enum ValidationError: String {
        case tooShort = "Username must be at least 3 characters"
        case tooLong = "Username must be 20 characters or less"
        case invalidChars = "Only letters, numbers, and underscores allowed"
        case reserved = "This username is not available"
        case profanity = "This username is not allowed"
    }

    static func validate(_ username: String) -> ValidationError? {
        let trimmed = username.trimmingCharacters(in: .whitespaces).lowercased()

        if trimmed.count < 3 { return .tooShort }
        if trimmed.count > 20 { return .tooLong }

        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_"))
        if trimmed.unicodeScalars.contains(where: { !allowed.contains($0) }) { return .invalidChars }

        if reservedUsernames.contains(trimmed) { return .reserved }
        if containsProfanity(trimmed) { return .profanity }

        return nil
    }

    private static let reservedUsernames: Set<String> = [
        // Brand / official
        "pearl", "crew_flow", "pearlapp", "pearl_app",
        "admin", "administrator", "mod", "moderator",
        "support", "help", "helpdesk", "contact",
        "team", "staff", "official", "verified",
        "system", "bot", "automod", "service",

        // Titles
        "ceo", "cto", "cfo", "coo", "founder", "cofounder", "co_founder",
        "owner", "president", "director", "manager",
        "executive", "vp", "chairman",

        // Generic reserved
        "root", "null", "undefined", "anonymous", "nobody",
        "info", "news", "blog", "api", "dev", "test", "demo",
        "account", "accounts", "billing", "sales",
        "login", "signin", "signup", "register",
        "settings", "config", "dashboard", "home",
        "notifications", "notification", "alert", "alerts",
        "security", "privacy", "legal", "terms",
        "feedback", "report", "abuse",
        "mail", "email", "postmaster", "webmaster",
    ]

    private static func containsProfanity(_ text: String) -> Bool {
        let profanityPatterns: [String] = [
            "fuck", "fck", "f_ck", "fuk", "fuq",
            "shit", "sh1t", "sht",
            "ass", "a55", "azz",
            "bitch", "b1tch", "btch",
            "dick", "d1ck", "dck",
            "cock", "c0ck",
            "pussy", "puss",
            "cunt", "c_nt",
            "damn", "dmn",
            "bastard", "bstrd",
            "whore", "wh0re",
            "slut", "sl_t",
            "nigger", "n1gger", "nigga", "n1gga",
            "faggot", "fag", "f4g",
            "retard", "retrd",
            "penis", "vagina",
            "porn", "p0rn",
            "sex", "s3x",
            "nazi", "naz1",
            "rape", "r4pe",
            "kill", "murder",
        ]

        for pattern in profanityPatterns {
            if text.contains(pattern) { return true }
        }
        return false
    }
}
