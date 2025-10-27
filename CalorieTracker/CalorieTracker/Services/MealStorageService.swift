import Foundation

class MealStorageService: ObservableObject {
    static let shared = MealStorageService()

    @Published var meals: [FoodItem] = []

    private let storageKey = "savedMeals"

    private init() {
        loadMeals()
    }

    func saveMeal(_ meal: FoodItem) {
        meals.insert(meal, at: 0)
        persistMeals()
    }

    func deleteMeal(_ meal: FoodItem) {
        meals.removeAll { $0.id == meal.id }
        persistMeals()
    }

    func getTodaysMeals() -> [FoodItem] {
        let calendar = Calendar.current
        return meals.filter { calendar.isDateInToday($0.timestamp) }
    }

    func getTodaysTotalCalories() -> Double {
        getTodaysMeals().reduce(0) { $0 + $1.calories }
    }

    private func persistMeals() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(meals)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("Failed to save meals: \(error)")
        }
    }

    private func loadMeals() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return
        }

        do {
            let decoder = JSONDecoder()
            meals = try decoder.decode([FoodItem].self, from: data)
        } catch {
            print("Failed to load meals: \(error)")
        }
    }

    func clearAllMeals() {
        meals.removeAll()
        persistMeals()
    }
}
