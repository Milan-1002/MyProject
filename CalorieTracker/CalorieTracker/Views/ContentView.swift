import SwiftUI

struct ContentView: View {
    @StateObject private var storageService = MealStorageService.shared
    @State private var selectedImage: UIImage?
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var showingAnalysis = false
    @State private var imageSource: UIImagePickerController.SourceType = .camera

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 30) {
                    Spacer()

                    VStack(spacing: 10) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white)

                        Text("Calorie Tracker")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)

                        Text("Snap a photo to analyze your meal")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding()

                    Spacer()

                    // Today's Summary
                    if !storageService.meals.isEmpty {
                        VStack(spacing: 15) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Today's Total")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.9))
                                    Text("\(Int(storageService.getTodaysTotalCalories())) cal")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text("Meals")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.9))
                                    Text("\(storageService.getTodaysMeals().count)")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(15)
                        }
                        .padding(.horizontal)
                    }

                    // Action Buttons
                    VStack(spacing: 15) {
                        Button(action: {
                            imageSource = .camera
                            showingCamera = true
                        }) {
                            HStack {
                                Image(systemName: "camera.fill")
                                    .font(.title2)
                                Text("Take Photo")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(.blue)
                            .cornerRadius(15)
                        }

                        Button(action: {
                            imageSource = .photoLibrary
                            showingImagePicker = true
                        }) {
                            HStack {
                                Image(systemName: "photo.fill")
                                    .font(.title2)
                                Text("Choose from Library")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.9))
                            .foregroundColor(.blue)
                            .cornerRadius(15)
                        }

                        NavigationLink(destination: HistoryView()) {
                            HStack {
                                Image(systemName: "clock.fill")
                                    .font(.title2)
                                Text("View History")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.8))
                            .foregroundColor(.blue)
                            .cornerRadius(15)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $selectedImage, isPresented: $showingImagePicker, sourceType: imageSource)
            }
            .sheet(isPresented: $showingCamera) {
                ImagePicker(image: $selectedImage, isPresented: $showingCamera, sourceType: .camera)
            }
            .onChange(of: selectedImage) { newImage in
                if newImage != nil {
                    showingAnalysis = true
                }
            }
            .fullScreenCover(isPresented: $showingAnalysis) {
                if let image = selectedImage {
                    FoodAnalysisView(image: image, isPresented: $showingAnalysis)
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
