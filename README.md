# CalorAI

## **Project Idea & Overview:**

**CalorAI** is an AI-powered nutrition tracking application developed using Flutter. The application helps users analyze their meals, estimate nutritional values, track daily calories and macronutrients, generate personalized meal plans, and receive nutrition guidance through an AI-powered coach.

## **Application Workflow:**

1. User creates an account.
2. User completes the nutrition profile.
3. User analyzes a food image or searches for food.
4. The application estimates nutritional information.
5. User reviews and saves the meal.
6. Daily nutrition progress is updated.
7. User can generate a nutrition plan or ask the AI Coach.

## **Project Structure:**

### **Main project folders:**

| Folder | Responsibility |
| --- | --- |
| `models/` | Defines data models such as Meal, NutritionPlan, and NutritionProfile. |
| `screens/` | Contains the application's UI screens. |
| `widgets/` | Contains reusable UI components. |
| `providers/` | Manages application state using Riverpod. |
| `services/` | Handles business logic and communication with Firebase and AI services. |
| `theme/` | Defines application colors and themes |

## **Main files:**

- `main.dart`: Initializes Firebase and starts the application.
- `app.dart`: Configures the main application widget, routing, and theme.
- `pubspec.yaml`: Defines dependencies, assets, and project configuration

## **Application Architecture**
![CalorAI Application Architecture](architecture.png)

## **Technologies Used**

CalorAI is built using the following technologies and packages:

| Technology                  | Purpose                                                                                                      |
| --------------------------- | ------------------------------------------------------------------------------------------------------------ |
| **Flutter**                 | Cross-platform framework used to build the application UI.                                                   |
| **Dart**                    | Programming language used to develop the application.                                                        |
| **Firebase Core**           | Initializes and connects the application to Firebase.                                                        |
| **Firebase Authentication** | Handles user registration and login.                                                                         |
| **Cloud Firestore**         | Stores user profiles, meals, and nutrition plans.                                                            |
| **Firebase AI Logic**       | Connects the application to Gemini AI for food image analysis, meal plan generation, and nutrition coaching. |
| **Flutter Riverpod**        | Manages application state and connects UI screens with providers.                                            |
| **GoRouter**                | Handles navigation between application screens.                                                              |
| **Dio**                     | Handles HTTP requests for external nutrition lookup services.                                                |
| **Image Picker**            | Allows users to select or capture food images.                                                               |
| **Google Fonts**            | Provides custom typography.                                                                                  |
| **Lottie**                  | Displays animated assets in the application.                                                                 |

## **Project Requirements**
## *1. User Authentication*
CalorAI uses Firebase Authentication to allow users to create accounts and log in securely using their email and password.

Related Files:
lib/services/auth_service.dart
lib/screens/login.dart
lib/screens/signup.dart

## *2. User Profile & Personalization*
CalorAI allows users to complete a nutrition profile by providing their personal and fitness-related information. The application uses this information to personalize daily nutrition goals and generate meal plans based on the user's needs.

Related Files:
lib/services/user_service.dart — Saves and retrieves user profile data from Cloud Firestore.
lib/models/nutrition_profile_model.dart — Represents the user's nutrition profile.
lib/screens/nutrition_profils.dart — Allows users to enter their personal and nutrition information.

## *3. AI Food Recognition & Nutrition Analysis*
CalorAI uses Gemini AI through Firebase AI Logic to analyze food images and estimate their nutritional information. The system identifies the food, estimates its ingredients and portion weight, and provides estimated calories, protein, carbohydrates, and fat.

Users can review the analysis, adjust the portion size, and confirm the meal before saving it.

Related Files:
lib/services/food_ai_service.dart — Sends food images to Gemini and processes the AI analysis result.
lib/screens/add_meal.dart — Allows users to select food images, view analysis results, adjust portion size, and save meals.
lib/models/meal_model.dart — Represents the saved meal and its nutritional information.

## *4. Food Search & Nutrition Data Lookup*
CalorAI allows users to search for food items and retrieve their nutritional information from an external food data source "Open Food Facts". This feature provides an alternative to image-based food analysis and helps users find food information before tracking their meals.

Related Files:
lib/screens/food_search_screen.dart — Provides the food search interface and displays search results.
Food search service — Handles HTTP requests using Dio to retrieve food information.
