import Foundation
import UIKit

class FoodRecognitionService {
    static let shared = FoodRecognitionService()

    private init() {}

    // MARK: - API Configuration
    // Configure your API endpoint and key here
    private let apiEndpoint = "YOUR_API_ENDPOINT"
    private let apiKey = "YOUR_API_KEY"

    func analyzeFood(image: UIImage) async throws -> NutritionalInfo {
        // Convert image to base64
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw FoodRecognitionError.invalidImage
        }

        let base64Image = imageData.base64EncodedString()

        // For demonstration, you can integrate with:
        // 1. Anthropic Claude API (vision capabilities)
        // 2. OpenAI GPT-4 Vision
        // 3. Google Cloud Vision + Nutrition API
        // 4. Custom Core ML model

        // Example implementation using a vision API
        let result = try await callVisionAPI(base64Image: base64Image)
        return result
    }

    private func callVisionAPI(base64Image: String) async throws -> NutritionalInfo {
        // This is a placeholder implementation
        // Replace with your actual API integration

        // Example: Using Anthropic Claude API
        guard let url = URL(string: "https://api.anthropic.com/v1/messages") else {
            throw FoodRecognitionError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let prompt = """
        Analyze this food image and provide detailed nutritional information.
        Return a JSON response with the following structure:
        {
            "foodName": "name of the food",
            "calories": estimated total calories,
            "protein": grams of protein,
            "carbs": grams of carbohydrates,
            "fat": grams of fat,
            "servingSize": "estimated serving size",
            "confidence": confidence score between 0 and 1
        }

        Be as accurate as possible with calorie estimation based on visible portion sizes.
        If multiple food items are present, provide combined nutritional information.
        """

        let requestBody: [String: Any] = [
            "model": "claude-3-5-sonnet-20241022",
            "max_tokens": 1024,
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "image",
                            "source": [
                                "type": "base64",
                                "media_type": "image/jpeg",
                                "data": base64Image
                            ]
                        ],
                        [
                            "type": "text",
                            "text": prompt
                        ]
                    ]
                ]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw FoodRecognitionError.apiError
        }

        // Parse the response
        let nutritionalInfo = try parseAPIResponse(data: data)
        return nutritionalInfo
    }

    private func parseAPIResponse(data: Data) throws -> NutritionalInfo {
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

        guard let content = json?["content"] as? [[String: Any]],
              let firstContent = content.first,
              let text = firstContent["text"] as? String else {
            throw FoodRecognitionError.parseError
        }

        // Extract JSON from the text response
        let jsonString = extractJSON(from: text)
        guard let jsonData = jsonString.data(using: .utf8) else {
            throw FoodRecognitionError.parseError
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let nutritionalInfo = try decoder.decode(NutritionalInfo.self, from: jsonData)

        return nutritionalInfo
    }

    private func extractJSON(from text: String) -> String {
        // Extract JSON from markdown code blocks or plain text
        if let jsonStart = text.range(of: "{"),
           let jsonEnd = text.range(of: "}", options: .backwards) {
            return String(text[jsonStart.lowerBound...jsonEnd.lowerBound])
        }
        return text
    }

    // Mock implementation for testing without API
    func analyzeFoodMock(image: UIImage) async throws -> NutritionalInfo {
        // Simulate API delay
        try await Task.sleep(nanoseconds: 1_000_000_000)

        // Return mock data
        return NutritionalInfo(
            foodName: "Mixed Salad with Grilled Chicken",
            calories: 350,
            protein: 35,
            carbs: 25,
            fat: 12,
            servingSize: "1 plate (~300g)",
            confidence: 0.85
        )
    }
}

enum FoodRecognitionError: LocalizedError {
    case invalidImage
    case invalidURL
    case apiError
    case parseError
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Invalid image format"
        case .invalidURL:
            return "Invalid API URL"
        case .apiError:
            return "API request failed"
        case .parseError:
            return "Failed to parse response"
        case .networkError:
            return "Network connection error"
        }
    }
}
