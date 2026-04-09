import SwiftUI

/// Messages — coaching updates, check-in prompts, system notifications.
/// Phase 1: read-only inbox.
struct MessagesView: View {
    @State private var state: LoadingState<MessagesData> = .loading

    var body: some View {
        NavigationStack {
            AsyncContentView(state: state) { data in
                Group {
                    if data.messages.isEmpty {
                        EmptyStateView(
                            icon: "message",
                            title: "No Messages",
                            message: "Coaching updates will appear here."
                        )
                    } else {
                        List {
                            ForEach(data.messages) { message in
                                NavigationLink {
                                    MessageDetailView(message: message)
                                } label: {
                                    MessageRow(message: message)
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Messages")
            }
        }
        .task { await load() }
    }

    private func load() async {
        try? await Task.sleep(nanoseconds: 500_000_000)
        state = .loaded(MessagesData.mock)
    }
}

// MARK: - Data Models

struct MessagesData {
    let messages: [Message]

    static var mock: MessagesData {
        MessagesData(
            messages: [
                Message(id: 1, sender: "Coach", subject: "Week 8 check-in", body: "Great progress on your deadlift! Let's review your split for week 9.", timestamp: Date().addingTimeInterval(-3600), isRead: false),
                Message(id: 2, sender: "System", subject: "Meal plan updated", body: "Your cutting meal plan has been adjusted to 2050 kcal.", timestamp: Date().addingTimeInterval(-86400), isRead: true),
                Message(id: 3, sender: "Coach", subject: "Recovery feedback", body: "Your HRV looks good. Keep the sleep consistent.", timestamp: Date().addingTimeInterval(-172800), isRead: true),
            ]
        )
    }
}

struct Message: Identifiable {
    let id: Int
    let sender: String
    let subject: String
    let body: String
    let timestamp: Date
    let isRead: Bool
}

struct MessageRow: View {
    let message: Message

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(message.sender == "Coach" ? Color.blue : Color.gray)
                .frame(width: 36, height: 36)
                .overlay(
                    Text(String(message.sender.prefix(1)))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                )
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(message.sender)
                        .font(.subheadline)
                        .fontWeight(message.isRead ? .regular : .semibold)
                    Spacer()
                    Text(message.timestamp, style: .relative)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                Text(message.subject)
                    .font(.body)
                    .fontWeight(message.isRead ? .regular : .semibold)
                    .lineLimit(1)
                Text(message.body)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

struct MessageDetailView: View {
    let message: Message

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    Circle()
                        .fill(message.sender == "Coach" ? Color.blue : Color.gray)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Text(String(message.sender.prefix(1)))
                                .font(.callout)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        )
                    VStack(alignment: .leading, spacing: 4) {
                        Text(message.sender)
                            .font(.headline)
                        Text(message.timestamp, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                Divider()
                Text(message.subject)
                    .font(.title3)
                    .fontWeight(.semibold)
                Text(message.body)
                    .font(.body)
            }
            .padding()
        }
        .navigationTitle("Message")
        .navigationBarTitleDisplayMode(.inline)
    }
}
