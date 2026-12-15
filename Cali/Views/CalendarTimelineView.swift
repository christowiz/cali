//
//  CalendarTimelineView.swift
//  cali
//

import SwiftUI

struct CalendarTimelineView: View {
    let events: [CalendarEvent]
    let currentDate: Date
    let selectedDate: Date
    /// Configured work hours. The timeline expands beyond them to fit events; hours outside are shaded.
    let workStartHour: Int
    let workEndHour: Int
    let scrollToNow: Bool
    let onJoin: (CalendarEvent) -> Void

    @State private var selectedEvent: CalendarEvent?

    private let hourHeight: CGFloat = 60
    private let timeColumnWidth: CGFloat = 56
    private let contentLeading: CGFloat = 8
    private let contentTrailing: CGFloat = 8
    private let columnGap: CGFloat = 3
    private let detailCardEstimatedHeight: CGFloat = 220
    private let topPadding: CGFloat = 10
    private let minBlockHeight: CGFloat = 28

    // MARK: - Visible Range

    private var dayStart: Date {
        Calendar.current.startOfDay(for: selectedDate)
    }

    /// Hours since the start of the selected day, clamped to 0...24 so events that cross midnight stay on screen.
    private func hourOffset(for date: Date) -> Double {
        let calendar = Calendar.current
        if date <= dayStart { return 0 }
        guard let nextDay = calendar.date(byAdding: .day, value: 1, to: dayStart) else { return 24 }
        if date >= nextDay { return 24 }
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        return Double(hour) + Double(minute) / 60.0
    }

    private var effectiveStartHour: Int {
        let firstEvent = events.map { hourOffset(for: $0.startDate) }.min() ?? Double(workStartHour)
        return max(0, min(workStartHour, Int(firstEvent.rounded(.down))))
    }

    private var effectiveEndHour: Int {
        let lastEvent = events.map { hourOffset(for: $0.endDate) }.max() ?? Double(workEndHour)
        let end = min(24, max(workEndHour, Int(lastEvent.rounded(.up))))
        return max(end, effectiveStartHour + 1)
    }

    private var totalHeight: CGFloat {
        CGFloat(effectiveEndHour - effectiveStartHour) * hourHeight + topPadding
    }

    /// Extra space at the bottom when a card is shown near the end of the timeline.
    private var bottomPadding: CGFloat {
        guard let selected = selectedEvent else { return 0 }
        let cardTop = yPosition(for: selected.startDate) + blockHeight(for: selected)
        let remaining = totalHeight - cardTop
        return max(detailCardEstimatedHeight - remaining + 16, 0)
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    private var eventLayouts: [String: OverlapLayout.LayoutInfo] {
        OverlapLayout.compute(for: events)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: true) {
                hourGrid
                    .frame(height: totalHeight + bottomPadding)
                    .overlay(alignment: .topLeading) {
                        GeometryReader { geometry in
                            eventBlocksLayer(totalWidth: geometry.size.width)
                        }
                    }
                    .overlay(alignment: .topLeading) {
                        if isToday {
                            currentTimeIndicator
                        }
                    }
                    .id("timeline")
            }
            .onAppear {
                scrollToRelevantPosition(proxy: proxy)
            }
            .onChange(of: selectedDate) {
                selectedEvent = nil
                scrollToRelevantPosition(proxy: proxy)
            }
        }
    }

    // MARK: - Hour Grid

    private var hourGrid: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: topPadding)

            ForEach(effectiveStartHour..<effectiveEndHour, id: \.self) { hour in
                let isOffHours = hour < workStartHour || hour >= workEndHour

                HStack(alignment: .top, spacing: 0) {
                    Text(hourLabel(hour))
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.white.opacity(isOffHours ? 0.2 : 0.35))
                        .frame(width: timeColumnWidth, alignment: .trailing)
                        .padding(.trailing, 8)
                        .offset(y: -7)

                    VStack {
                        Rectangle()
                            .fill(Color.white.opacity(0.08))
                            .frame(height: 0.5)
                        Spacer()
                    }
                    .background(isOffHours ? Color.black.opacity(0.25) : Color.clear)
                }
                .frame(height: hourHeight)
                .id(hour)
            }

            // Extra space for detail card overflow
            if bottomPadding > 0 {
                Color.clear.frame(height: bottomPadding)
            }
        }
    }

    // MARK: - Event Blocks + Inline Detail Card

    private func eventBlocksLayer(totalWidth: CGFloat) -> some View {
        let availableWidth = totalWidth - timeColumnWidth - contentLeading - contentTrailing
        let layouts = eventLayouts

        return ZStack(alignment: .topLeading) {
            // Background tap to dismiss detail card
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        selectedEvent = nil
                    }
                }

            // Event blocks
            ForEach(events) { event in
                let layout = layouts[event.id] ?? OverlapLayout.LayoutInfo(column: 0, totalColumns: 1)
                let colWidth = availableWidth / CGFloat(layout.totalColumns)
                let blockWidth = colWidth - columnGap
                let height = blockHeight(for: event)

                let xCenter = timeColumnWidth + contentLeading
                    + CGFloat(layout.column) * colWidth
                    + blockWidth / 2
                let yCenter = yPosition(for: event.startDate) + height / 2

                EventBlockView(event: event) {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        selectedEvent = selectedEvent?.id == event.id ? nil : event
                    }
                }
                .frame(width: blockWidth, height: height)
                .position(x: xCenter, y: yCenter)
            }

            // Inline detail card below the selected event
            if let selected = selectedEvent {
                let cardTop = yPosition(for: selected.startDate) + blockHeight(for: selected) + 6

                VStack(spacing: 0) {
                    Color.clear.frame(height: cardTop)

                    EventDetailCard(event: selected) { onJoin(selected) }
                        .padding(.leading, timeColumnWidth + contentLeading)
                        .padding(.trailing, contentTrailing)
                        .transition(.opacity.combined(with: .move(edge: .top)))

                    Spacer(minLength: 0)
                }
                .zIndex(100)
            }
        }
    }

    // MARK: - Current Time Indicator

    private var currentTimeIndicator: some View {
        let yPos = currentTimeYPosition

        return HStack(spacing: 0) {
            Circle()
                .fill(.yellow)
                .frame(width: 8, height: 8)
                .padding(.leading, timeColumnWidth)

            Rectangle()
                .fill(.yellow)
                .frame(height: 1.5)
        }
        .offset(y: yPos - 4)
    }

    // MARK: - Position Calculations

    private func yPosition(for date: Date) -> CGFloat {
        let offset = hourOffset(for: date) - Double(effectiveStartHour)
        return topPadding + CGFloat(offset) * hourHeight
    }

    /// Height of the visible part of an event within the selected day.
    private func blockHeight(for event: CalendarEvent) -> CGFloat {
        let hours = hourOffset(for: event.endDate) - hourOffset(for: event.startDate)
        return max(CGFloat(hours) * hourHeight, minBlockHeight)
    }

    private var currentTimeYPosition: CGFloat {
        yPosition(for: currentDate)
    }

    // MARK: - Helpers

    private func hourLabel(_ hour: Int) -> String {
        let normalized = hour % 24
        let period = normalized >= 12 ? "PM" : "AM"
        let displayHour = normalized == 0 ? 12 : (normalized > 12 ? normalized - 12 : normalized)
        return "\(displayHour) \(period)"
    }

    private func scrollToRelevantPosition(proxy: ScrollViewProxy) {
        guard scrollToNow else {
            proxy.scrollTo("timeline", anchor: .top)
            return
        }

        let anchorHour: Int
        if isToday {
            anchorHour = Int(hourOffset(for: currentDate)) - 1
        } else if let first = events.map({ hourOffset(for: $0.startDate) }).min() {
            anchorHour = Int(first) - 1
        } else {
            anchorHour = workStartHour
        }

        let target = min(max(anchorHour, effectiveStartHour), effectiveEndHour - 1)
        // Defer so the grid has laid out before scrolling.
        DispatchQueue.main.async {
            proxy.scrollTo(target, anchor: .top)
        }
    }
}

// MARK: - Overlap Layout Engine

private enum OverlapLayout {

    struct LayoutInfo {
        let column: Int
        let totalColumns: Int
    }

    static func compute(for events: [CalendarEvent]) -> [String: LayoutInfo] {
        guard !events.isEmpty else { return [:] }

        let sorted = events.sorted {
            if $0.startDate == $1.startDate {
                return $0.endDate > $1.endDate
            }
            return $0.startDate < $1.startDate
        }

        let eventColumn = assignColumns(sorted)
        return buildLayoutMap(sorted: sorted, eventColumn: eventColumn)
    }

    private static func assignColumns(_ sorted: [CalendarEvent]) -> [String: Int] {
        var columnEndTimes: [Date] = []
        var eventColumn: [String: Int] = [:]

        for event in sorted {
            var assignedColumn: Int?

            for i in 0..<columnEndTimes.count {
                if columnEndTimes[i] <= event.startDate {
                    columnEndTimes[i] = event.endDate
                    assignedColumn = i
                    break
                }
            }

            if let col = assignedColumn {
                eventColumn[event.id] = col
            } else {
                eventColumn[event.id] = columnEndTimes.count
                columnEndTimes.append(event.endDate)
            }
        }

        return eventColumn
    }

    private static func buildLayoutMap(
        sorted: [CalendarEvent],
        eventColumn: [String: Int]
    ) -> [String: LayoutInfo] {
        var visited = Set<String>()
        var result: [String: LayoutInfo] = [:]

        for event in sorted {
            guard !visited.contains(event.id) else { continue }

            var group: [CalendarEvent] = []
            var queue = [event]

            while !queue.isEmpty {
                let current = queue.removeFirst()
                guard !visited.contains(current.id) else { continue }
                visited.insert(current.id)
                group.append(current)

                for other in sorted where !visited.contains(other.id) {
                    if overlaps(current, other) {
                        queue.append(other)
                    }
                }
            }

            let maxCol = group.compactMap { eventColumn[$0.id] }.max() ?? 0
            let totalColumns = maxCol + 1

            for member in group {
                result[member.id] = LayoutInfo(
                    column: eventColumn[member.id] ?? 0,
                    totalColumns: totalColumns
                )
            }
        }

        return result
    }

    private static func overlaps(_ a: CalendarEvent, _ b: CalendarEvent) -> Bool {
        a.startDate < b.endDate && b.startDate < a.endDate
    }
}
