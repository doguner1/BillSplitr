//
//  ActivityView.swift
//  BillSplitr
//
//  Created on 2025
//

import SwiftUI

struct ActivityView: View {
    @State private var activities: [Activity] = Activity.mockActivities
    @State private var isLoading = false
    
    var groupedActivities: [Date: [Activity]] {
        Dictionary(grouping: activities) { activity in
            Calendar.current.startOfDay(for: activity.createdAt)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if activities.isEmpty {
                    EmptyStateView(
                        icon: "clock.circle",
                        title: "No Activity Yet",
                        message: "Your recent activities will appear here",
                        actionTitle: nil,
                        action: nil
                    )
                } else {
                    List {
                        ForEach(groupedActivities.keys.sorted(by: >), id: \.self) { date in
                            Section(header: Text(formatSectionHeader(date))) {
                                ForEach(groupedActivities[date] ?? []) { activity in
                                    ActivityRowView(activity: activity)
                                        .listRowBackground(Color.appCardBackground)
                                        .listRowSeparator(.hidden)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Activity")
            .refreshable {
                await loadActivities()
            }
            .task {
                await loadActivities()
            }
        }
    }
    
    private func formatSectionHeader(_ date: Date) -> String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else if calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear) {
            return "This Week"
        } else {
            return date.formatted(style: .medium)
        }
    }
    
    private func loadActivities() async {
        isLoading = true
        // TODO: Fetch activities from Supabase
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        isLoading = false
    }
}

// MARK: - Activity Row View

struct ActivityRowView: View {
    let activity: Activity
    
    var body: some View {
        HStack(spacing: K.Spacing.md) {
            // Icon
            ZStack {
                Circle()
                    .fill(activity.type.color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: activity.type.icon)
                    .font(.title3)
                    .foregroundColor(activity.type.color)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(activity.description)
                    .font(.system(size: 15))
                    .foregroundColor(.appTextPrimary)
                    .lineLimit(2)
                
                Text(activity.createdAt.timeAgo())
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            Spacer()
        }
        .padding(.vertical, K.Spacing.sm)
    }
}

// MARK: - Preview

struct ActivityView_Previews: PreviewProvider {
    static var previews: some View {
        ActivityView()
    }
}
