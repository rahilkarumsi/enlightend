import SwiftUI
import UserNotifications

// A genuinely working feature, not a placeholder screen: one optional,
// local-only daily reminder, scheduled entirely on-device via
// UNUserNotificationCenter — no backend involved, no account field to
// sync. Reached from ProfileView's "Notifications" row, previously a
// dead tap.
//
// Deliberately just one reminder, no streaks, no read-count pressure,
// no per-story nudges — matching PRODUCT.md's anti-reference ("not a
// gamified habit tracker") and the same quiet, easy-to-ignore register
// FestivalCalendar's TodaysStoryBanner already established elsewhere
// in the Library feature.
struct NotificationsView: View {
    private static let reminderIdentifier = "daily-reading-reminder"

    @AppStorage("notifications.reminderEnabled") private var reminderEnabled = false
    @AppStorage("notifications.reminderMinutes") private var reminderMinutes = 20 * 60 // 8:00 PM
    @State private var permissionDenied = false

    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                var comps = DateComponents()
                comps.hour = reminderMinutes / 60
                comps.minute = reminderMinutes % 60
                return Calendar.current.date(from: comps) ?? Date()
            },
            set: { newDate in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                reminderMinutes = (comps.hour ?? 20) * 60 + (comps.minute ?? 0)
                if reminderEnabled { scheduleReminder() }
            }
        )
    }

    var body: some View {
        ZStack {
            LibraryPalette.bgScreen.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    topBar
                    header
                    card
                    if permissionDenied {
                        deniedNotice.padding(.top, 16)
                    }
                }
                .padding(.top, 8)
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onChange(of: reminderEnabled) { _, enabled in
            handleToggle(enabled)
        }
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            BackButton()
            Text("My journey")
                .font(LibraryPalette.Font.frauncesRegular(15.5))
                .foregroundStyle(LibraryPalette.textSecondary)
            Spacer()
        }
        .padding(.vertical, 16)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notifications")
                .font(LibraryPalette.Font.frauncesMedium(26))
                .foregroundStyle(LibraryPalette.textPrimary)
            Text("A quiet nudge to return, nothing more. No streaks, no unread counts piling up — just an occasional reminder that the library is waiting, if you want it.")
                .font(LibraryPalette.Font.interRegular(13.5))
                .foregroundStyle(LibraryPalette.textSecondary)
                .lineSpacing(5)
        }
        .padding(.bottom, 22)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Daily reading reminder")
                        .font(LibraryPalette.Font.frauncesMedium(15.5))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    Text("One reminder a day, at a time you choose.")
                        .font(LibraryPalette.Font.interRegular(12))
                        .foregroundStyle(LibraryPalette.textMuted)
                }
                Spacer(minLength: 12)
                Toggle("", isOn: $reminderEnabled)
                    .labelsHidden()
                    .tint(LibraryPalette.accent)
            }
            .padding(16)

            if reminderEnabled {
                Divider().overlay(LibraryPalette.hairline)
                HStack {
                    Text("Remind me at")
                        .font(LibraryPalette.Font.interRegular(14))
                        .foregroundStyle(LibraryPalette.textPrimary)
                    Spacer()
                    DatePicker("", selection: reminderTime, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .tint(LibraryPalette.accent)
                }
                .padding(16)
            }
        }
        .background(LibraryPalette.bgCard)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(LibraryPalette.hairline, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var deniedNotice: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Notifications are turned off for enlightend in Settings. Enable them there for a reminder to reach you.")
                .font(LibraryPalette.Font.interRegular(13))
                .foregroundStyle(LibraryPalette.textSecondary)
                .lineSpacing(4)
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            } label: {
                Text("Open Settings")
                    .font(LibraryPalette.Font.interSemiBold(13))
                    .foregroundStyle(LibraryPalette.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LibraryPalette.bgCardRaised)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(LibraryPalette.hairline, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func handleToggle(_ enabled: Bool) {
        guard enabled else {
            cancelReminder()
            return
        }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                if granted {
                    permissionDenied = false
                    scheduleReminder()
                } else {
                    permissionDenied = true
                    reminderEnabled = false
                }
            }
        }
    }

    private func scheduleReminder() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [Self.reminderIdentifier])

        let content = UNMutableNotificationContent()
        content.title = "enlightend"
        content.body = "A quiet moment to continue where you left off, whenever you're ready."
        content.sound = .default

        var comps = DateComponents()
        comps.hour = reminderMinutes / 60
        comps.minute = reminderMinutes % 60
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)

        let request = UNNotificationRequest(identifier: Self.reminderIdentifier, content: content, trigger: trigger)
        center.add(request)
    }

    private func cancelReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.reminderIdentifier])
    }
}

private struct BackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button { dismiss() } label: {
            Circle()
                .fill(LibraryPalette.bgCardRaised)
                .overlay(Circle().stroke(LibraryPalette.hairlineStrong, lineWidth: 1))
                .frame(width: 32, height: 32)
                .overlay(
                    Image(systemName: "chevron.left")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(LibraryPalette.textPrimary)
                )
        }
    }
}
