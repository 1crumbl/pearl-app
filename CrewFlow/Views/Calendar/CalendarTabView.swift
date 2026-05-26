import SwiftUI

struct CalendarTabView: View {
    @EnvironmentObject var jobVM: JobViewModel
    @EnvironmentObject var clientVM: ClientViewModel
    @State private var selectedDate = Date()

    var jobsOnDate: [Job] {
        jobVM.getByDate(selectedDate)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DatePicker("", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding(.horizontal)
                    .tint(Color(hex: "3478F6"))

                Divider()

                if jobsOnDate.isEmpty {
                    Spacer()
                    Text("No jobs on this day")
                        .foregroundStyle(.secondary)
                    Spacer()
                } else {
                    List(jobsOnDate) { job in
                        NavigationLink {
                            JobDetailView(job: job)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(job.title).font(.body.weight(.medium))
                                Text("\(clientVM.getById(job.clientId)?.name ?? "Unknown")  ·  \(job.startTime) - \(job.endTime)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Calendar")
        }
    }
}
