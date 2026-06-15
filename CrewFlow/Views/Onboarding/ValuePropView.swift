import SwiftUI

struct ValuePropView: View {
    @State private var currentPage = 0
    var onContinue: () -> Void

    private let accent = Color.pearlAccent

    private let pages: [(icon: String, title: String, subtitle: String)] = [
        ("hammer.fill", "Manage Your Jobs",
         "Schedule, track, and complete jobs with ease. Set recurring appointments and never miss a deadline."),
        ("doc.text.fill", "Invoicing Made Easy",
         "Create professional invoices and quotes, track payments, and export PDFs — all in one place."),
        ("person.2.fill", "Your Clients, Organized",
         "Keep every client's details, job history, and invoices at your fingertips.")
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(pages.indices, id: \.self) { index in
                    VStack(spacing: 24) {
                        Spacer()

                        ZStack {
                            Circle()
                                .fill(accent.opacity(0.12))
                                .frame(width: 120, height: 120)
                            Image(systemName: pages[index].icon)
                                .font(.system(size: 48, weight: .medium))
                                .foregroundStyle(accent)
                        }

                        Text(pages[index].title)
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)

                        Text(pages[index].subtitle)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)

                        Spacer()
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: currentPage)

            // Page dots
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    Capsule()
                        .fill(currentPage == i ? accent : Color(.systemGray4))
                        .frame(width: currentPage == i ? 24 : 8, height: 8)
                }
            }
            .padding(.bottom, 32)

            Button {
                if currentPage < 2 {
                    withAnimation { currentPage += 1 }
                } else {
                    onContinue()
                }
            } label: {
                Text(currentPage == 2 ? "Get Started" : "Continue")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(accent)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
        }
        .background(Color(.systemBackground))
    }
}
