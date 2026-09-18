//
//  CalendarsSettingsView.swift
//  cali
//

import EventKit
import SwiftUI

struct CalendarsSettingsView: View {
    let calendarService: CalendarService
    @Bindable var settings: AppSettings
    var onCalendarToggled: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Calendars")
                .font(.system(size: 24, weight: .bold))
                .padding(.bottom, 24)

            if calendarService.calendarsBySource.isEmpty {
                emptyState
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(calendarService.calendarsBySource, id: \.source) { group in
                            calendarSourceSection(group.source, calendars: group.calendars)
                        }
                    }
                }
            }

            Spacer()

            HStack {
                Spacer()
                Text("version 1.0.0")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(32)
    }

    // MARK: - Source Section

    private func calendarSourceSection(_ source: String, calendars: [EKCalendar]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text(source)
                    .font(.system(size: 14, weight: .semibold))

                Spacer()

                Text("Show")
                    .frame(width: toggleColumnWidth)
                Text("Auto-join")
                    .frame(width: toggleColumnWidth)
            }
            .font(.system(size: 11))
            .foregroundStyle(.secondary)
            .padding(.bottom, 4)

            ForEach(calendars, id: \.calendarIdentifier) { calendar in
                calendarRow(calendar)
                Divider()
            }
        }
    }

    private func calendarRow(_ calendar: EKCalendar) -> some View {
        let id = calendar.calendarIdentifier
        let isVisible = settings.isCalendarEnabled(id)

        return HStack(spacing: 10) {
            Circle()
                .fill(Color(cgColor: calendar.cgColor))
                .frame(width: 10, height: 10)

            Text(calendar.title)
                .font(.system(size: 13))

            Spacer()

            Toggle("", isOn: Binding(
                get: { settings.isCalendarEnabled(id) },
                set: { _ in
                    settings.toggleCalendar(id)
                    onCalendarToggled?()
                }
            ))
            .toggleStyle(.switch)
            .labelsHidden()
            .controlSize(.small)
            .frame(width: toggleColumnWidth)

            Toggle("", isOn: Binding(
                get: { settings.isAutoJoinEnabled(forCalendar: id) },
                set: { _ in settings.toggleAutoJoin(forCalendar: id) }
            ))
            .toggleStyle(.switch)
            .labelsHidden()
            .controlSize(.small)
            .frame(width: toggleColumnWidth)
            .disabled(!isVisible)
            .opacity(isVisible ? 1 : 0.4)
            .help("Automatically open this calendar's meetings when they start")
        }
        .padding(.vertical, 4)
    }

    private var toggleColumnWidth: CGFloat { 56 }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 28))
                .foregroundStyle(.tertiary)

            Text("No calendars found")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)

            Text("Make sure calendar access is granted in System Settings.")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}
