# Calorie Tracker iOS App

A powerful iOS application that uses AI-powered image recognition to estimate calories and nutritional information from food photos.

## Features

- **AI-Powered Food Recognition**: Take a photo of your meal and get instant calorie estimates
- **Detailed Nutritional Information**: View calories, protein, carbs, and fat content
- **Meal History**: Track all your meals with timestamps and photos
- **Daily Summary**: See your total calories and meal count for the day
- **Beautiful UI**: Modern SwiftUI interface with smooth animations
- **Photo Library Integration**: Choose from existing photos or take new ones
- **Confidence Scores**: AI provides confidence levels for its estimates

## Requirements

- iOS 15.0 or later
- Xcode 14.0 or later
- Swift 5.7 or later
- Camera-enabled iOS device (iPhone or iPad)

## Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd MyProject
```

### 2. Open in Xcode

```bash
open CalorieTracker/CalorieTracker.xcodeproj
```

If the project file doesn't exist, create a new iOS App project in Xcode:
1. Open Xcode
2. Select "Create a new Xcode project"
3. Choose "iOS" > "App"
4. Product Name: CalorieTracker
5. Interface: SwiftUI
6. Language: Swift
7. Save it in the `CalorieTracker` directory

Then, add all the Swift files from the `CalorieTracker/CalorieTracker` directory to your project.

### 3. Configure API Integration

The app uses AI vision APIs for food recognition. You have several options:

#### Option A: Anthropic Claude API (Recommended)

1. Get an API key from [Anthropic](https://www.anthropic.com/)
2. Open `Services/FoodRecognitionService.swift`
3. Replace `YOUR_API_KEY` with your Anthropic API key:

```swift
private let apiKey = "sk-ant-your-api-key-here"
```

#### Option B: OpenAI GPT-4 Vision

1. Get an API key from [OpenAI](https://platform.openai.com/)
2. Modify the `callVisionAPI` method to use OpenAI's endpoint
3. Update the request format accordingly

#### Option C: Use Mock Data (For Testing)

The app currently uses mock data by default. In `FoodAnalysisView.swift`, line 125:

```swift
// Currently using mock data
let info = try await FoodRecognitionService.shared.analyzeFoodMock(image: image)

// For production, uncomment this line:
// let info = try await FoodRecognitionService.shared.analyzeFood(image: image)
```

### 4. Build and Run

1. Select your target device or simulator
2. Press `Cmd + R` to build and run
3. Grant camera and photo library permissions when prompted

## Project Structure

```
CalorieTracker/
├── CalorieTracker/
│   ├── CalorieTrackerApp.swift          # Main app entry point
│   ├── Models/
│   │   └── FoodItem.swift               # Data models for food items
│   ├── Services/
│   │   ├── FoodRecognitionService.swift # AI-powered food analysis
│   │   ├── MealStorageService.swift     # Local data persistence
│   │   └── ImagePicker.swift            # Camera/photo library integration
│   ├── Views/
│   │   ├── ContentView.swift            # Main landing screen
│   │   ├── FoodAnalysisView.swift       # Food analysis results
│   │   └── HistoryView.swift            # Meal history and tracking
│   ├── Assets.xcassets/                 # App icons and images
│   ├── Preview Content/                 # SwiftUI preview assets
│   └── Info.plist                       # App permissions and config
└── README.md
```

## How It Works

### 1. Capture Food Image
- Tap "Take Photo" to use your camera
- Or tap "Choose from Library" to select an existing photo

### 2. AI Analysis
- The image is sent to an AI vision API
- The AI identifies the food items and portion sizes
- Nutritional information is calculated based on the analysis

### 3. View Results
- See estimated calories prominently displayed
- View detailed macronutrient breakdown (protein, carbs, fat)
- Check the confidence score of the analysis

### 4. Save and Track
- Save meals to your history
- View daily summaries of calorie intake
- Browse past meals with photos and timestamps

## Technical Details

### AI Integration

The app uses Vision AI APIs to analyze food images. The current implementation supports:

- **Anthropic Claude 3.5 Sonnet**: Best for accurate food recognition and detailed analysis
- **OpenAI GPT-4 Vision**: Alternative option with strong performance
- **Mock Data**: For development and testing without API costs

### Data Storage

- **UserDefaults**: Meal history is stored locally using UserDefaults
- **JSON Encoding**: Food items are encoded/decoded for persistence
- **Image Compression**: Photos are compressed to JPEG at 70% quality to save space

### Accuracy Optimization

The AI prompt is optimized for accuracy:
- Requests visible portion size analysis
- Asks for combined totals when multiple items present
- Includes confidence scoring
- Provides serving size context

## Customization

### Modifying the AI Prompt

Edit the prompt in `FoodRecognitionService.swift` to adjust the analysis:

```swift
let prompt = """
Analyze this food image and provide detailed nutritional information.
[Customize your instructions here]
"""
```

### Adjusting Nutritional Display

Modify `FoodAnalysisView.swift` to show additional nutrients or change the layout.

### Styling

All colors and fonts can be customized in the respective view files. The app uses SwiftUI's native components for consistency.

## API Costs

### Anthropic Claude API
- Claude 3.5 Sonnet: ~$0.003 per image analysis
- Includes detailed nutritional breakdown
- High accuracy for food recognition

### OpenAI GPT-4 Vision
- GPT-4 Vision: ~$0.01 per image analysis
- Similar accuracy to Claude
- Well-documented API

### Cost Optimization Tips
- Use image compression (already implemented)
- Cache common food items
- Implement rate limiting
- Use mock data during development

## Troubleshooting

### Camera Not Working
- Ensure you've granted camera permissions in Settings > Privacy > Camera
- Check that Info.plist contains `NSCameraUsageDescription`
- Test on a physical device (simulators have limited camera support)

### API Errors
- Verify your API key is correct
- Check your API account has available credits
- Ensure you have internet connectivity
- Review error messages in the console

### Build Errors
- Clean build folder: `Cmd + Shift + K`
- Update to latest Xcode version
- Ensure deployment target is iOS 15.0+

## Future Enhancements

- [ ] Barcode scanning for packaged foods
- [ ] Custom food database integration
- [ ] Export meal history to CSV
- [ ] Weekly/monthly calorie charts
- [ ] Meal planning features
- [ ] Integration with HealthKit
- [ ] Multiple user profiles
- [ ] Cloud sync across devices
- [ ] Custom calorie goals and tracking
- [ ] Recipe nutritional calculator

## Privacy

- All food images and meal data are stored locally on your device
- Images are only sent to the AI API for analysis
- No data is shared with third parties beyond the chosen AI provider
- You can delete all history at any time

## License

This project is provided as-is for educational and personal use.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Credits

Built with:
- SwiftUI for the interface
- Anthropic Claude API for AI vision capabilities
- Native iOS frameworks (UIKit, Foundation)

---

Made with care for health-conscious iOS users.
