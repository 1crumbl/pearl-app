import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var jobVM: JobViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @EnvironmentObject var invoiceVM: InvoiceViewModel
    @State private var showAddJob = false

    private let accent = Color(hex: "3478F6")

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Hi, \(userVM.displayName)")
                                .font(.system(size: 30, weight: .heavy))
                            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button {
                            Haptics.light()
                            showAddJob = true
                        } label: {
                            Circle()
                                .fill(accent)
                                .frame(width: 40, height: 40)
                                .overlay(Image(systemName: "plus").font(.system(size: 18, weight: .medium)).foregroundStyle(.white))
                                .shadow(color: accent.opacity(0.3), radius: 12, y: 4)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                    // Stats
                    HStack(spacing: 12) {
                        StatCard(value: "\(jobVM.completedToday)/\(jobVM.todayJobs.count)", label: "Today", icon: "checkmark.circle", color: .green)
                        StatCard(value: "\(jobVM.getByStatus(.scheduled).count)", label: "Upcoming", icon: "clock", color: .blue)
                        StatCard(value: "$\(Int(invoiceVM.unpaidTotal))", label: "Unpaid", icon: "doc.text", color: accent)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)

                    // Job sections
                    let upcoming = jobVM.getByStatus(.scheduled).sorted { $0.scheduledDate < $1.scheduledDate }
                    let inProgress = jobVM.getByStatus(.inProgress)
                    let completed = jobVM.getByStatus(.completed).sorted { $0.scheduledDate > $1.scheduledDate }

                    if upcoming.isEmpty && inProgress.isEmpty && completed.isEmpty {
                        EmptyStateView(
                            icon: "hammer.fill",
                            title: "No jobs yet",
                            subtitle: "Tap + to schedule your first job"
                        )
                        .padding(.top, 60)
                    }

                    if !upcoming.isEmpty { jobSection("Upcoming", jobs: upcoming) }
                    if !inProgress.isEmpty { jobSection("In Progress", jobs: inProgress) }
                    if !completed.isEmpty { jobSection("Completed", jobs: completed) }

                    Spacer().frame(height: 100)
                }
            }
            .background(Color(.systemGroupedBackground))
            .sheet(isPresented: $showAddJob) { NavigationStack { JobFormView() } }
        }
    }

    func jobSection(_ title: String, jobs: [Job]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .padding(.horizontal, 24)
                .padding(.top, 28)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(jobs) { job in JobCard(job: job) }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 20, weight: .bold))
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.04), radius: 10, y: 2)
    }
}

// MARK: - Job Card
struct JobCard: View {
    let job: Job
    @EnvironmentObject var clientVM: ClientViewModel
    @EnvironmentObject var jobVM: JobViewModel

    private var color: Color {
        switch job.status {
        case .scheduled: return .blue
        case .inProgress: return Color(hex: "3478F6")
        case .completed: return .green
        case .cancelled: return .gray
        }
    }

    var body: some View {
        NavigationLink {
            JobDetailView(job: job)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Circle().fill(color).frame(width: 8, height: 8)
                    Text(job.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(job.status == .completed ? .secondary : .primary)
                        .strikethrough(job.status == .completed)
                        .lineLimit(1)
                    Spacer()
                    if job.price > 0 {
                        Text("$\(Int(job.price))")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(hex: "3478F6"))
                    }
                }
                Text(clientVM.getById(job.clientId)?.name ?? "Unknown")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                HStack {
                    Image(systemName: "calendar").font(.caption).foregroundStyle(.tertiary)
                    Text("\(job.scheduledDate.formatted(.dateTime.month(.abbreviated).day()))  \(job.startTime)")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    Spacer()
                    Button {
                        Haptics.medium()
                        var updated = job
                        updated.status = job.status == .completed ? .scheduled : .completed
                        jobVM.update(updated)
                    } label: {
                        Circle()
                            .fill(job.status == .completed ? color : .clear)
                            .frame(width: 24, height: 24)
                            .overlay(Circle().stroke(job.status == .completed ? color : Color(.systemGray4), lineWidth: 1.5))
                            .overlay {
                                if job.status == .completed {
                                    Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(width: 240, height: 110)
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 12, y: 3)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color(.systemGray6))
                    .frame(width: 80, height: 80)
                Image(systemName: icon)
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(Color(.systemGray2))
            }
            Text(title)
                .font(.system(size: 20, weight: .bold))
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Haptics
struct Haptics {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
