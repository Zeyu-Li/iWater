//
//  WaterWidgetBundle.swift
//  WaterWidget
//
//  Created by Andrew Li on 2025-12-10.
//

import WidgetKit
import SwiftUI
import AppIntents

// 1. The Data Entry
struct SimpleEntry: TimelineEntry {
    let date: Date
    let isWatered: Bool
}

// 2. The Provider (The Logic)
struct Provider: TimelineProvider {
    
    let appGroupIdentifier = "group.com.i.water"
    let storageKey = "watering_history_key"

    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), isWatered: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        // For the preview gallery, we show a generic state
        let entry = SimpleEntry(date: Date(), isWatered: false)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> ()) {
        
        var isWateredToday = false
        
        // Read from the shared Group
        if let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier),
           let data = sharedDefaults.data(forKey: storageKey),
           let logs = try? JSONDecoder().decode([Date].self, from: data),
           let lastLog = logs.first {
            isWateredToday = Calendar.current.isDateInToday(lastLog)
        }

        let currentEntry = SimpleEntry(date: Date(), isWatered: isWateredToday)
        
        // Refresh at midnight to reset the icon
        let tomorrow = Calendar.current.startOfDay(for: Date().addingTimeInterval(86400))
        let resetEntry = SimpleEntry(date: tomorrow, isWatered: false)

        let timeline = Timeline(entries: [currentEntry, resetEntry], policy: .never)
        completion(timeline)
    }
}

// 3. The View (What it looks like)
struct WaterWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        // We use a Button with an Intent to handle the click
        Button(intent: WaterPlantIntent()) {
            ZStack {
                // The background must be inside the button to be clickable
                AccessoryWidgetBackground()
                
                if entry.isWatered {
                    Image(systemName: "checkmark.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .padding(6)
                        .foregroundColor(.green)
                } else {
                    Image(systemName: "drop.fill")
                        .resizable()
                        .scaledToFit()
                        .padding(8)
                        .foregroundColor(.cyan)
                }
            }
            // CRITICAL FIX: Force the content to fill the entire complication slot
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle()) // Ensures the empty space is also clickable
        }
        .buttonStyle(.plain) // Removes standard borders that shrink the click area
        .widgetLabel("Water Tracker")
    }
}

// 4. The Configuration
@main
struct WaterWidget: Widget {
    let kind: String = "WaterWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            WaterWidgetEntryView(entry: entry)
                // This ensures the background color/style adapts to the watch face
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Water Tracker")
        .description("Tap to water your plant.")
        .supportedFamilies([.accessoryCircular])
    }
}

// 5. The Interaction Logic (App Intent)// 5. The Interaction Logic (App Intent)
struct WaterPlantIntent: AppIntent {
    static var title: LocalizedStringResource = "Water Plant"
    
    // CRITICAL FIX: Explicitly tell the system NOT to open the app
    static var openAppWhenRun: Bool = false
    
    let appGroupIdentifier = "group.com.i.water"
    let storageKey = "watering_history_key"
    
    init() {}

    func perform() async throws -> some IntentResult {
        if let sharedDefaults = UserDefaults(suiteName: appGroupIdentifier) {
            
            var logs: [Date] = []
            if let data = sharedDefaults.data(forKey: storageKey),
               let savedLogs = try? JSONDecoder().decode([Date].self, from: data) {
                logs = savedLogs
            }
            
            if let lastLog = logs.first, Calendar.current.isDateInToday(lastLog) {
                logs.removeFirst()
            } else {
                logs.insert(Date(), at: 0)
            }
            
            if let encoded = try? JSONEncoder().encode(logs) {
                sharedDefaults.set(encoded, forKey: storageKey)
            }
            
            // Reload the widget timeline immediately
            WidgetCenter.shared.reloadAllTimelines()
        }
        
        return .result()
    }
}
