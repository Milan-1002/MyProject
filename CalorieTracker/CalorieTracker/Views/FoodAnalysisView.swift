import SwiftUI

struct FoodAnalysisView: View {
    let image: UIImage
    @Binding var isPresented: Bool

    @State private var isAnalyzing = false
    @State private var nutritionalInfo: NutritionalInfo?
    @State private var errorMessage: String?
    @State private var showingSaveConfirmation = false

    @StateObject private var storageService = MealStorageService.shared

    var body: some View {
        NavigationView {
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Food Image
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 300)
                            .clipped()
                            .cornerRadius(15)
                            .shadow(radius: 5)
                            .padding(.horizontal)

                        if isAnalyzing {
                            VStack(spacing: 15) {
                                ProgressView()
                                    .scaleEffect(1.5)
                                Text("Analyzing your food...")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else if let info = nutritionalInfo {
                            // Results
                            VStack(spacing: 20) {
                                // Food Name
                                VStack(spacing: 5) {
                                    Text(info.foodName)
                                        .font(.system(size: 28, weight: .bold))
                                        .multilineTextAlignment(.center)

                                    Text(info.servingSize)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)

                                    HStack(spacing: 5) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                        Text("\(Int(info.confidence * 100))% Confidence")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding()

                                // Calories Highlight
                                VStack {
                                    Text("\(Int(info.calories))")
                                        .font(.system(size: 60, weight: .bold))
                                        .foregroundColor(.blue)
                                    Text("Calories")
                                        .font(.title3)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 25)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(15)
                                .padding(.horizontal)

                                // Macronutrients
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Nutritional Breakdown")
                                        .font(.headline)
                                        .padding(.bottom, 5)

                                    MacroNutrientRow(
                                        icon: "flame.fill",
                                        color: .orange,
                                        label: "Protein",
                                        value: "\(Int(info.protein))g"
                                    )

                                    MacroNutrientRow(
                                        icon: "leaf.fill",
                                        color: .green,
                                        label: "Carbohydrates",
                                        value: "\(Int(info.carbs))g"
                                    )

                                    MacroNutrientRow(
                                        icon: "drop.fill",
                                        color: .yellow,
                                        label: "Fat",
                                        value: "\(Int(info.fat))g"
                                    )
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(15)
                                .shadow(radius: 2)
                                .padding(.horizontal)

                                // Save Button
                                Button(action: saveMeal) {
                                    HStack {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.title2)
                                        Text("Save to History")
                                            .font(.headline)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(15)
                                }
                                .padding(.horizontal)
                                .padding(.top, 10)
                            }
                        } else if let error = errorMessage {
                            VStack(spacing: 15) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(.red)
                                Text("Analysis Failed")
                                    .font(.headline)
                                Text(error)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)

                                Button("Try Again") {
                                    analyzeFood()
                                }
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                            .padding()
                        }

                        Spacer()
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Food Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
            .alert("Meal Saved!", isPresented: $showingSaveConfirmation) {
                Button("View History") {
                    isPresented = false
                }
                Button("Done") {
                    isPresented = false
                }
            } message: {
                Text("Your meal has been saved to your history.")
            }
            .onAppear {
                analyzeFood()
            }
        }
    }

    private func analyzeFood() {
        isAnalyzing = true
        errorMessage = nil
        nutritionalInfo = nil

        Task {
            do {
                // Use mock data for testing, replace with actual API call
                let info = try await FoodRecognitionService.shared.analyzeFoodMock(image: image)
                // For production, use:
                // let info = try await FoodRecognitionService.shared.analyzeFood(image: image)

                await MainActor.run {
                    nutritionalInfo = info
                    isAnalyzing = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isAnalyzing = false
                }
            }
        }
    }

    private func saveMeal() {
        guard let info = nutritionalInfo else { return }

        let meal = FoodItem(
            name: info.foodName,
            calories: info.calories,
            protein: info.protein,
            carbs: info.carbs,
            fat: info.fat,
            servingSize: info.servingSize,
            confidence: info.confidence,
            image: image
        )

        storageService.saveMeal(meal)
        showingSaveConfirmation = true
    }
}

struct MacroNutrientRow: View {
    let icon: String
    let color: Color
    let label: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 30)

            Text(label)
                .font(.body)

            Spacer()

            Text(value)
                .font(.body)
                .fontWeight(.semibold)
        }
    }
}
