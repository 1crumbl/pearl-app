import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var subVM: SubscriptionViewModel
    @Environment(\.openURL) private var openURL
    private let accent = Color.pearlAccent

    // TODO: Replace with your actual URLs before submitting to App Store
    private let privacyURL = URL(string: "https://yourwebsite.com/privacy")!
    private let termsURL = URL(string: "https://yourwebsite.com/terms")!

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Icon
            ZStack {
                Circle()
                    .fill(accent.opacity(0.1))
                    .frame(width: 100, height: 100)
                Image(systemName: "lock.fill")
                    .font(.system(size: 36, weight: .light))
                    .foregroundStyle(accent)
            }

            Spacer().frame(height: 28)

            Text("Your free trial has ended")
                .font(.system(size: 24, weight: .bold))
                .multilineTextAlignment(.center)

            Text("Subscribe to Pearl Pro to keep\nmanaging your jobs and invoices.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 8)

            Spacer().frame(height: 28)

            // Features
            VStack(alignment: .leading, spacing: 16) {
                featureRow("briefcase.fill", "Unlimited jobs & clients")
                featureRow("doc.text.fill", "Invoices & PDF export")
                featureRow("repeat", "Recurring job scheduling")
                featureRow("camera.fill", "Job photos & expenses")
                featureRow("chart.bar.fill", "CSV data export")
            }
            .padding(.horizontal, 40)

            Spacer().frame(height: 32)

            // Plan picker
            HStack(spacing: 12) {
                ForEach(SubPlan.allCases) { plan in
                    planCard(plan)
                }
            }
            .padding(.horizontal, 24)

            Spacer()

            // Error message
            if let error = subVM.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 8)
            }

            // Subscribe button
            Button {
                Task { await subVM.purchase() }
            } label: {
                Group {
                    if subVM.isPurchasing {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Subscribe \(subVM.selectedPlan.label)")
                    }
                }
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .tint(accent)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal, 32)
            .disabled(subVM.isPurchasing)

            // Restore
            Button {
                Task { await subVM.restore() }
            } label: {
                Text("Restore Purchase")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 12)
            .disabled(subVM.isPurchasing)

            Spacer().frame(height: 12)

            Text("Payment will be charged to your Apple ID account. Subscription automatically renews unless cancelled at least 24 hours before the end of the current period.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            HStack(spacing: 16) {
                Button { openURL(privacyURL) } label: {
                    Text("Privacy Policy")
                }
                Button { openURL(termsURL) } label: {
                    Text("Terms of Use")
                }
            }
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Color(.systemBackground))
    }

    func planCard(_ plan: SubPlan) -> some View {
        let isSelected = subVM.selectedPlan == plan

        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                subVM.selectedPlan = plan
            }
        } label: {
            VStack(spacing: 6) {
                if let badge = plan.badge {
                    Text(badge)
                        .font(.system(size: 9, weight: .bold))
                        .textCase(.uppercase)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(accent)
                        .clipShape(Capsule())
                } else {
                    Spacer().frame(height: 16)
                }

                Text(plan.label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isSelected ? accent : .secondary)

                Text(subVM.priceString(for: plan))
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundStyle(isSelected ? .primary : .secondary)

                Text(plan.periodLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 4)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? accent.opacity(0.08) : Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? accent : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    func featureRow(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(accent)
                .frame(width: 24)
            Text(text)
                .font(.subheadline.weight(.medium))
        }
    }
}
