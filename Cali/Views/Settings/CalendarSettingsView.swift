//
//  CalendarSettingsView.swift
//  cali
//

import SwiftUI

struct CalendarSettingsView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Calendar")
                .font(.system(size: 24, weight: .bold))
                .padding(.bottom, 24)

            // Work day start
            VStack(alignment: .leading, spacing: 8) {
                Text("Work Day Starts")
                    .font(.system(size: 13, weight: .semibold))

                Text("Start of your work hours. Events outside work hours still show, on shaded rows.\nValue is in 24 hour format, eg: 0 = 12am and 17 = 5pm")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    Slider(
                        value: $settings.earliestVisibleHour,
                        in: 0...Double(max(Int(settings.latestVisibleHour) - 1, 1)),
                        step: 1
                    )

                    Text("\(Int(settings.earliestVisibleHour))")
                        .font(.system(size: 14, design: .monospaced))
                        .frame(width: 40)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(.controlBackgroundColor))
                        )
                }

                HStack {
                    Text("0")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                    Spacer()
                    Text("\(max(Int(settings.latestVisibleHour) - 1, 1))")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.bottom, 28)

            // Work day end
            VStack(alignment: .leading, spacing: 8) {
                Text("Work Day Ends")
                    .font(.system(size: 13, weight: .semibold))

                Text("End of your work hours. The calendar expands past this to fit later events.\nValue is in 24 hour format, eg: 0 = 12am and 17 = 5pm")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)

                HStack(spacing: 12) {
                    Slider(
                        value: $settings.latestVisibleHour,
                        in: Double(Int(settings.earliestVisibleHour) + 1)...23,
                        step: 1
                    )

                    Text("\(Int(settings.latestVisibleHour))")
                        .font(.system(size: 14, design: .monospaced))
                        .frame(width: 40)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(.controlBackgroundColor))
                        )
                }

                HStack {
                    Text("\(Int(settings.earliestVisibleHour) + 1)")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                    Spacer()
                    Text("23")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.bottom, 28)

            // Scroll to now
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Scroll to current time when opening")
                        .font(.system(size: 13, weight: .semibold))

                    Text("Today opens about an hour before now. Other days open just before the first event.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Toggle("", isOn: $settings.scrollToNowOnOpen)
                    .toggleStyle(.switch)
                    .labelsHidden()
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
}
