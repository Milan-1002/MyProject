import Foundation
import UIKit

struct FoodItem: Identifiable, Codable {
    let id: UUID
    let name: String
    let calories: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    let servingSize: String
    let confidence: Double
    let timestamp: Date

    var imageData: Data?

    var image: UIImage? {
        guard let data = imageData else { return nil }
        return UIImage(data: data)
    }

    init(id: UUID = UUID(),
         name: String,
         calories: Double,
         protein: Double = 0,
         carbs: Double = 0,
         fat: Double = 0,
         servingSize: String = "1 serving",
         confidence: Double = 0.0,
         timestamp: Date = Date(),
         image: UIImage? = nil) {
        self.id = id
        self.name = name
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.servingSize = servingSize
        self.confidence = confidence
        self.timestamp = timestamp
        self.imageData = image?.jpegData(compressionQuality: 0.7)
    }
}

struct NutritionalInfo: Codable {
    let foodName: String
    let calories: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    let servingSize: String
    let confidence: Double
}
