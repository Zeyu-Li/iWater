//
//  HistoryView.swift
//  waterreminder
//
//  Created by Andrew Li on 2025-12-08.
//


import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: WaterTrackerViewModel
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("History")
                .font(.headline)
                .foregroundColor(.accentColor)
                .padding(.leading)
            
            if viewModel.wateringLogs.isEmpty {
                Spacer()
                Text("No records found. 🤷")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                Spacer()
            } else {
                List {
                    ForEach(viewModel.wateringLogs, id: \.self) { date in
                        HStack {
                            // Left side: Icon and Date
                            Image(systemName: "drop.fill")
                                .font(.caption2)
                                .foregroundColor(.cyan)
                            
                            VStack(alignment: .leading) {
                                Text(date, format: .dateTime.month().day())
                                    .fontWeight(.bold)
                                Text(date, format: .dateTime.hour().minute())
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer() // Pushes the X button to the far right
                            
                            // Right side: Delete Button
                            Button(action: {
                                viewModel.deleteLog(date)
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(.gray.opacity(0.6)) // Subtle gray
                            }
                            .buttonStyle(.plain) // Keeps the click area specific to the icon
                            .frame(width: 30, height: 30) // Ensures a good hit target size
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
    }
}
