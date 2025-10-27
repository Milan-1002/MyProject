import SwiftUI

struct HistoryView: View {
    @StateObject private var storageService = MealStorageService.shared
    @State private var showingDeleteAlert = false
    @State private var mealToDelete: FoodItem?

    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground)
                .ignoresSafeArea()

            if storageService.meals.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "tray.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    Text("No Meals Yet")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text("Start tracking by taking a photo of your food!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            } else {
                ScrollView {
                    VStack(spacing: 20) {
                        // Summary Card
                        TodaySummaryCard(storageService: storageService)
                            .padding(.horizontal)
                            .padding(.top)

                        // Meals List
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Recent Meals")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)

                            ForEach(groupedMeals.keys.sorted(by: >), id: \.self) { date in
                                Section(header: SectionHeaderView(date: date)) {
                                    ForEach(groupedMeals[date] ?? []) { meal in
                                        MealRowView(meal: meal, onDelete: {
                                            mealToDelete = meal
                                            showingDeleteAlert = true
                                        })
                                    }
                                }
                            }
                        }
                        .padding(.bottom)
                    }
                }
            }
        }
        .navigationTitle("Meal History")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if !storageService.meals.isEmpty {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(role: .destructive, action: {
                            storageService.clearAllMeals()
                        }) {
                            Label("Clear All History", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .alert("Delete Meal?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let meal = mealToDelete {
                    storageService.deleteMeal(meal)
                }
            }
        } message: {
            Text("Are you sure you want to delete this meal?")
        }
    }

    private var groupedMeals: [String: [FoodItem]] {
        Dictionary(grouping: storageService.meals) { meal in
            formatDate(meal.timestamp)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

struct TodaySummaryCard: View {
    @ObservedObject var storageService: MealStorageService

    var body: some View {
        VStack(spacing: 15) {
            HStack {
                Text("Today's Summary")
                    .font(.headline)
                Spacer()
                Text(Date(), style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 20) {
                StatBox(
                    icon: "flame.fill",
                    color: .orange,
                    value: "\(Int(storageService.getTodaysTotalCalories()))",
                    label: "Calories"
                )

                StatBox(
                    icon: "fork.knife",
                    color: .blue,
                    value: "\(storageService.getTodaysMeals().count)",
                    label: "Meals"
                )

                StatBox(
                    icon: "chart.line.uptrend.xyaxis",
                    color: .green,
                    value: "\(Int(averageCalories))",
                    label: "Avg/Meal"
                )
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(radius: 2)
    }

    private var averageCalories: Double {
        let meals = storageService.getTodaysMeals()
        guard !meals.isEmpty else { return 0 }
        return storageService.getTodaysTotalCalories() / Double(meals.count)
    }
}

struct StatBox: View {
    let icon: String
    let color: Color
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.title3)
                .fontWeight(.bold)

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .cornerRadius(10)
    }
}

struct SectionHeaderView: View {
    let date: String

    var body: some View {
        Text(date)
            .font(.headline)
            .foregroundColor(.secondary)
            .padding(.horizontal)
            .padding(.top, 10)
    }
}

struct MealRowView: View {
    let meal: FoodItem
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 15) {
            // Food Image
            if let image = meal.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 70, height: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 70, height: 70)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }

            // Meal Info
            VStack(alignment: .leading, spacing: 5) {
                Text(meal.name)
                    .font(.headline)
                    .lineLimit(2)

                Text(meal.servingSize)
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack(spacing: 15) {
                    Label("\(Int(meal.calories)) cal", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundColor(.orange)

                    Text(formatTime(meal.timestamp))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            // Macros Summary
            VStack(alignment: .trailing, spacing: 3) {
                MacroLabel(label: "P", value: Int(meal.protein), color: .orange)
                MacroLabel(label: "C", value: Int(meal.carbs), color: .green)
                MacroLabel(label: "F", value: Int(meal.fat), color: .yellow)
            }
            .font(.caption2)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(radius: 1)
        .padding(.horizontal)
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct MacroLabel: View {
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        HStack(spacing: 2) {
            Text(label)
                .fontWeight(.semibold)
                .foregroundColor(color)
            Text("\(value)g")
                .foregroundColor(.secondary)
        }
    }
}

struct HistoryView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            HistoryView()
        }
    }
}
