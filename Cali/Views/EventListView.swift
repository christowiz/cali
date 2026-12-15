//
//  EventListView.swift
//  cali
//

import SwiftUI

/// Agenda-style list of the selected day's events. Never clips events, regardless of hour or time zone.
struct EventListView: View {
    let events: [CalendarEvent]
    let currentDate: Date
    let selectedDate: Date
    let scrollToNow: Bool
    let onJoin: (CalendarEvent) -> Void

    @State private var selectedEvent: CalendarEvent?

    private let rowHeight: CGFloat = 48
    private let nowMarkerID = "now-marker"
    private let topID = "list-top"

    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    private var sortedEvents: [CalendarEvent] {
        events.sorted {
            $0.startDate == $1.startDate ? $0.endDate < $1.endDate : $0.startDate < $1.startDate
        }
    }

    /// Index of the first event that has not yet ended, used to place the "Now" divider on today.
    private var nowIndex: Int? {
        guard isToday else { return nil }
        return sortedEvents.firstIndex { $0.endDate > currentDate } ?? sortedEvents.count
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(alignment: .leading, spacing: 6) {
                    Color.clear.frame(height: 4).id(topID)

                    ForEach(Array(sortedEvents.enumerated()), id: \.element.id) { index, event in
                        if index == nowIndex {
                            nowDivider
                        }
                        row(for: event)
                    }

                    if nowIndex == sortedEvents.count {
                        nowDivider
                    }
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 10)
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

    // MARK: - Rows

    private func row(for event: CalendarEvent) -> some View {
        let isPast = isToday && event.endDate <= currentDate

        return VStack(spacing: 6) {
            EventBlockView(event: event) {
                withAnimation(.easeInOut(duration: 0.15)) {
                    selectedEvent = selectedEvent?.id == event.id ? nil : event
                }
            }
            .frame(height: rowHeight)
            .opacity(isPast ? 0.45 : 1)

            if selectedEvent?.id == event.id {
                EventDetailCard(event: event) { onJoin(event) }
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private var nowDivider: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(.yellow)
                .frame(width: 6, height: 6)
            Text("Now")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.yellow)
            Rectangle()
                .fill(.yellow)
                .frame(height: 1)
        }
        .padding(.vertical, 2)
        .id(nowMarkerID)
    }

    // MARK: - Scrolling

    private func scrollToRelevantPosition(proxy: ScrollViewProxy) {
        let target = scrollToNow && nowIndex != nil ? nowMarkerID : topID
        DispatchQueue.main.async {
            proxy.scrollTo(target, anchor: .top)
        }
    }
}
