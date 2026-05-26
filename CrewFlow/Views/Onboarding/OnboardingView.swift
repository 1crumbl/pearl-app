import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var userVM: UserViewModel
    @State private var page = 0
    @State private var displayName = ""
    @State private var username = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var usernameError: String?
    @State private var passwordError: String?
    @State private var showSignIn = false
    @State private var signInUsername = ""
    @State private var signInPassword = ""
    @State private var signInError: String?

    private let accent = Color(hex: "3478F6")

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer().frame(height: 100)

            Text("Welcome to")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.secondary)
            Text("Pearl")
                .font(.system(size: 34, weight: .heavy))
                .padding(.top, 2)

            Spacer().frame(height: 36)

            if page == 0 {
                Text("What's your name?")
                    .font(.system(size: 22, weight: .bold))
                Text("This is how you'll appear in Pearl.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)

                TextField("e.g. John", text: $displayName)
                    .font(.system(size: 18))
                    .padding(16)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.top, 20)
                    .textInputAutocapitalization(.words)

            } else if page == 1 {
                Text("Choose a username")
                    .font(.system(size: 22, weight: .bold))
                Text("This cannot be changed later.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)

                HStack(spacing: 2) {
                    Text("@").foregroundStyle(.secondary).font(.system(size: 18))
                    TextField("e.g. john_trades", text: $username)
                        .font(.system(size: 18))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .onChange(of: username) { usernameError = nil }
                }
                .padding(16)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(usernameError != nil ? Color.red.opacity(0.5) : Color.clear, lineWidth: 1.5))
                .padding(.top, 20)

                if let error = usernameError {
                    HStack(spacing: 6) {
                        Image(systemName: "xmark.circle.fill").font(.caption2).foregroundStyle(.red)
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                    .padding(.top, 8)
                }

            } else if page == 2 {
                Text("Create a password")
                    .font(.system(size: 22, weight: .bold))
                Text("At least 6 characters.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)

                SecureField("Password", text: $password)
                    .font(.system(size: 18))
                    .padding(16)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.top, 20)
                    .onChange(of: password) { passwordError = nil }

                SecureField("Confirm password", text: $confirmPassword)
                    .font(.system(size: 18))
                    .padding(16)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.top, 8)
                    .onChange(of: confirmPassword) { passwordError = nil }

                if let error = passwordError {
                    HStack(spacing: 6) {
                        Image(systemName: "xmark.circle.fill").font(.caption2).foregroundStyle(.red)
                        Text(error).font(.caption).foregroundStyle(.red)
                    }
                    .padding(.top, 8)
                }
            }

            Spacer()

            // Sign in link
            Button { showSignIn = true } label: {
                Text("Already have an account? ")
                    .foregroundStyle(.primary) +
                Text("Sign in")
                    .foregroundStyle(.primary)
                    .fontWeight(.bold)
            }
            .font(.subheadline)
            .frame(maxWidth: .infinity)
            .padding(.bottom, 16)

            Button { nextPage() } label: {
                Text(page == 2 ? "Get Started" : "Continue")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(accent)
            .clipShape(RoundedRectangle(cornerRadius: 14))

            // Page dots
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    Capsule()
                        .fill(page == i ? accent : Color(.systemGray4))
                        .frame(width: page == i ? 24 : 8, height: 8)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .padding(.horizontal, 32)
        .background(Color(.systemBackground))
        .sheet(isPresented: $showSignIn) {
            NavigationStack {
                VStack(spacing: 16) {
                    Text("Sign in to Pearl")
                        .font(.system(size: 22, weight: .bold))
                        .padding(.top, 20)

                    Text("Enter your username and password.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 2) {
                        Text("@").foregroundStyle(.secondary).font(.system(size: 18))
                        TextField("username", text: $signInUsername)
                            .font(.system(size: 18))
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .onChange(of: signInUsername) { signInError = nil }
                    }
                    .padding(16)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    SecureField("Password", text: $signInPassword)
                        .font(.system(size: 18))
                        .padding(16)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .onChange(of: signInPassword) { signInError = nil }

                    if let error = signInError {
                        HStack(spacing: 6) {
                            Image(systemName: "xmark.circle.fill").font(.caption2).foregroundStyle(.red)
                            Text(error).font(.caption).foregroundStyle(.red)
                        }
                    }

                    Button {
                        let cleaned = signInUsername.lowercased().trimmingCharacters(in: .whitespaces)
                        if cleaned.isEmpty || signInPassword.isEmpty {
                            signInError = "Enter your username and password"
                        } else if !KeychainService.verify(password: signInPassword, for: cleaned) {
                            signInError = "Incorrect username or password"
                        } else {
                            userVM.save(UserProfile(username: cleaned, displayName: cleaned))
                            showSignIn = false
                        }
                    } label: {
                        Text("Sign In")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(accent)
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                    Spacer()
                }
                .padding(.horizontal, 32)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showSignIn = false }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    func nextPage() {
        if page == 0 {
            guard !displayName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
            withAnimation(.easeInOut(duration: 0.3)) { page = 1 }
        } else if page == 1 {
            let cleaned = username.lowercased().trimmingCharacters(in: .whitespaces)
            if let error = UsernameValidator.validate(cleaned) {
                withAnimation(.easeInOut(duration: 0.2)) { usernameError = error.rawValue }
            } else {
                withAnimation(.easeInOut(duration: 0.3)) { page = 2 }
            }
        } else if page == 2 {
            if password.count < 6 {
                withAnimation { passwordError = "Password must be at least 6 characters" }
            } else if password != confirmPassword {
                withAnimation { passwordError = "Passwords don't match" }
            } else {
                let cleaned = username.lowercased().trimmingCharacters(in: .whitespaces)
                KeychainService.save(password: password, for: cleaned)
                userVM.save(UserProfile(username: cleaned,
                                       displayName: displayName.trimmingCharacters(in: .whitespaces)))
            }
        }
    }
}
