//
//  AppSettings.swift
//  cali
//

import Foundation
import ServiceManagement

enum EventViewMode: String {
    case timeline
    case list
}

@Observable
final class AppSettings {

    // MARK: - Preferences

    var autoJoinEnabled: Bool {
        didSet { UserDefaults.standard.set(autoJoinEnabled, forKey: "autoJoinEnabled") }
    }

    var launchAtLogin: Bool {
        didSet { updateLoginItem(enabled: launchAtLogin) }
    }

    // MARK: - Calendar

    var earliestVisibleHour: Double {
        didSet { UserDefaults.standard.set(earliestVisibleHour, forKey: "earliestVisibleHour") }
    }

    var latestVisibleHour: Double {
        didSet { UserDefaults.standard.set(latestVisibleHour, forKey: "latestVisibleHour") }
    }

    /// Scroll the panel to the current time (or first event) when it opens or the day changes.
    var scrollToNowOnOpen: Bool {
        didSet { UserDefaults.standard.set(scrollToNowOnOpen, forKey: "scrollToNowOnOpen") }
    }

    var eventViewMode: EventViewMode {
        didSet { UserDefaults.standard.set(eventViewMode.rawValue, forKey: "eventViewMode") }
    }

    // MARK: - Menu Bar

    var showEventTitle: Bool {
        didSet { UserDefaults.standard.set(showEventTitle, forKey: "showEventTitle") }
    }

    var maxEventTitleLength: Int {
        didSet { UserDefaults.standard.set(maxEventTitleLength, forKey: "maxEventTitleLength") }
    }

    var showSeconds: Bool {
        didSet { UserDefaults.standard.set(showSeconds, forKey: "showSeconds") }
    }

    // MARK: - Calendars

    var disabledCalendarIDs: Set<String> {
        didSet {
            UserDefaults.standard.set(Array(disabledCalendarIDs), forKey: "disabledCalendarIDs")
        }
    }

    /// Calendars opted *out* while `autoJoinEnabled` is on.
    var autoJoinDisabledCalendarIDs: Set<String> {
        didSet {
            UserDefaults.standard.set(
                Array(autoJoinDisabledCalendarIDs), forKey: "autoJoinDisabledCalendarIDs")
        }
    }

    /// Calendars opted *in* while `autoJoinEnabled` is off.
    var autoJoinEnabledCalendarIDs: Set<String> {
        didSet {
            UserDefaults.standard.set(
                Array(autoJoinEnabledCalendarIDs), forKey: "autoJoinEnabledCalendarIDs")
        }
    }

    // MARK: - Init

    init() {
        let defaults = UserDefaults.standard

        defaults.register(defaults: [
            "autoJoinEnabled": true,
            "earliestVisibleHour": 8.0,
            "latestVisibleHour": 20.0,
            "scrollToNowOnOpen": false,
            "eventViewMode": EventViewMode.timeline.rawValue,
            "showEventTitle": true,
            "maxEventTitleLength": 10,
            "showSeconds": false,
        ])

        self.autoJoinEnabled = defaults.bool(forKey: "autoJoinEnabled")
        self.launchAtLogin = SMAppService.mainApp.status == .enabled
        self.earliestVisibleHour = defaults.double(forKey: "earliestVisibleHour")
        self.latestVisibleHour = defaults.double(forKey: "latestVisibleHour")
        self.scrollToNowOnOpen = defaults.bool(forKey: "scrollToNowOnOpen")
        self.eventViewMode =
            EventViewMode(rawValue: defaults.string(forKey: "eventViewMode") ?? "") ?? .timeline
        self.showEventTitle = defaults.bool(forKey: "showEventTitle")
        self.maxEventTitleLength = defaults.integer(forKey: "maxEventTitleLength")
        self.showSeconds = defaults.bool(forKey: "showSeconds")

        let savedIDs = defaults.stringArray(forKey: "disabledCalendarIDs") ?? []
        self.disabledCalendarIDs = Set(savedIDs)

        let savedAutoJoinOffIDs = defaults.stringArray(forKey: "autoJoinDisabledCalendarIDs") ?? []
        self.autoJoinDisabledCalendarIDs = Set(savedAutoJoinOffIDs)

        let savedAutoJoinOnIDs = defaults.stringArray(forKey: "autoJoinEnabledCalendarIDs") ?? []
        self.autoJoinEnabledCalendarIDs = Set(savedAutoJoinOnIDs)
    }

    // MARK: - Login Item

    private func updateLoginItem(enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("[AppSettings] Failed to update login item: \(error.localizedDescription)")
            // Revert to actual system state without re-triggering didSet
            let actualStatus = SMAppService.mainApp.status == .enabled
            if launchAtLogin != actualStatus {
                launchAtLogin = actualStatus
            }
        }
    }

    // MARK: - Helpers

    func isCalendarEnabled(_ calendarID: String) -> Bool {
        !disabledCalendarIDs.contains(calendarID)
    }

    func toggleCalendar(_ calendarID: String) {
        if disabledCalendarIDs.contains(calendarID) {
            disabledCalendarIDs.remove(calendarID)
        } else {
            disabledCalendarIDs.insert(calendarID)
        }
    }

    /// `autoJoinEnabled` is the default for every calendar; each calendar may override it.
    func isAutoJoinEnabled(forCalendar calendarID: String) -> Bool {
        autoJoinEnabled
            ? !autoJoinDisabledCalendarIDs.contains(calendarID)
            : autoJoinEnabledCalendarIDs.contains(calendarID)
    }

    func toggleAutoJoin(forCalendar calendarID: String) {
        if autoJoinEnabled {
            if autoJoinDisabledCalendarIDs.contains(calendarID) {
                autoJoinDisabledCalendarIDs.remove(calendarID)
            } else {
                autoJoinDisabledCalendarIDs.insert(calendarID)
            }
        } else {
            if autoJoinEnabledCalendarIDs.contains(calendarID) {
                autoJoinEnabledCalendarIDs.remove(calendarID)
            } else {
                autoJoinEnabledCalendarIDs.insert(calendarID)
            }
        }
    }
}
