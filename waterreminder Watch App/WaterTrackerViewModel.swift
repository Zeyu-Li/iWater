import SwiftUI
import WatchKit
import WidgetKit
import UserNotifications
import Combine

class WaterTrackerViewModel: ObservableObject {
    @Published var wateringLogs: [Date] = [] {
        didSet {
            saveData()
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    private let appGroupIdentifier = "group.com.i.water" // Ensure this matches your project
    private let storageKey = "watering_history_key"
    
    // ----- play around with these values
    private let TESTING = false
    private let ALERT_TIME = 9 // APPLE suggest the alert times between 7-9am so user can see it
    private let DELAY_NOTIFICATION_DAYS = 4
    
    private let NOTIFICATION_TITLE = "Watering Reminder"
    private let NOTIFICATION_MESSAGE = "It's time to water your plants!"
    // -----
    
    var isWateredToday: Bool {
        guard let lastDate = wateringLogs.first else { return false }
        return Calendar.current.isDateInToday(lastDate)
    }
    
    /**
     * load the data from shared storage and request notification if not accepted
     */
    init() {
        loadData()
        requestNotificationPermission()
    }
    
    // MARK: - Intents
    
    func addLog() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            wateringLogs.insert(Date(), at: 0)
        }
        WKInterfaceDevice.current().play(.success)
        
        // 3. Trigger the rolling schedule logic
        scheduleMissedDayNotification()
    }
    func deleteLog(_ date: Date) {
            withAnimation {
                wateringLogs.removeAll { $0 == date }
            }
            // Haptic feedback for deletion (different feel: Click)
            WKInterfaceDevice.current().play(.click)
        }
    
    // MARK: - Notification Logic
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if granted {
                print("Notification permission granted!") // debug messages
            } else if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    private func scheduleMissedDayNotification() {
        let center = UNUserNotificationCenter.current()
        
        // A. Cancel any existing reminders.
        // If the user waters today, they don't need the reminder we set yesterday.
        center.removeAllPendingNotificationRequests()
        
        // B. Calculate the date: Today + X Days at ALERT_TIME (Default: 9:00 AM)
        // Example: Watered Thursday -> Missed Friday -> Remind Saturday (Thursday + 2)
        let calendar = Calendar.current
        guard let xDaysFromNow = calendar.date(byAdding: .day, value: DELAY_NOTIFICATION_DAYS, to: Date()),
              let notificationDate = calendar.date(bySettingHour: ALERT_TIME, minute: 0, second: 0, of: xDaysFromNow) else {
            return
        }
        
        // C. create the notification message
        let content = UNMutableNotificationContent()
        content.title = NOTIFICATION_TITLE
        content.body = NOTIFICATION_MESSAGE
        content.sound = .default
        
        // D. Create the Trigger
        // We break the date down into components for the trigger
        let triggerComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: notificationDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)
        
        // E. Schedule the Request
        let request = UNNotificationRequest(identifier: "MissedWateringReminder", content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            } else {
                print("Scheduled reminder for: \(notificationDate.formatted())")
            }
        }
    }
    
    // MARK: - Persistence
    
    private func saveData() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier) else { return }
        if let encoded = try? JSONEncoder().encode(wateringLogs) {
            sharedDefaults.set(encoded, forKey: storageKey)
        }
        
        if TESTING {
            // reset
            sharedDefaults.removeObject(forKey: storageKey)
        }
    }
    
    private func loadData() {
        guard let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier) else { return }
        if let data = sharedDefaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Date].self, from: data) {
            self.wateringLogs = decoded
        }
    }
}
