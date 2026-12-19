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

**Related Files:**
- lib/services/auth_service.dart
- lib/screens/login.dart
- lib/screens/signup.dart

## *2. User Profile & Personalization*
CalorAI allows users to complete a nutrition profile by providing their personal and fitness-related information. The application uses this information to personalize daily nutrition goals and generate meal plans based on the user's needs.

**Related Files:**
- lib/services/user_service.dart — Saves and retrieves user profile data from Cloud Firestore.
- lib/models/nutrition_profile_model.dart — Represents the user's nutrition profile.
- lib/screens/nutrition_profils.dart — Allows users to enter their personal and nutrition information.

## *3. AI Food Recognition & Nutrition Analysis*
CalorAI uses Gemini AI through Firebase AI Logic to analyze food images and estimate their nutritional information. The system identifies the food, estimates its ingredients and portion weight, and provides estimated calories, protein, carbohydrates, and fat.
Users can review the analysis, adjust the portion size, and confirm the meal before saving it.

**Related Files:**
- lib/services/food_ai_service.dart — Sends food images to Gemini and processes the AI analysis result.
- lib/screens/add_meal.dart — Allows users to select food images, view analysis results, adjust portion size, and save meals.
- lib/models/meal_model.dart — Represents the saved meal and its nutritional information.

## *4. Food Search & Nutrition Data Lookup*
CalorAI allows users to search for food items and retrieve their nutritional information from an external food data source "Open Food Facts". This feature provides an alternative to image-based food analysis and helps users find food information before tracking their meals.

**Related Files:**
- lib/screens/food_search_screen.dart — Provides the food search interface and displays search results.
- lib/services/nutrition_lookup_service.dart — Handles food searches using Dio and retrieves nutritional information from Open Food Facts

## *5. Meal Tracking & Daily Nutrition Progress*
CalorAI allows users to save their meals and track their daily nutritional intake. The application stores meal information in Cloud Firestore and uses Riverpod to manage meal data and update the user interface.
Users can monitor their daily calories, protein, carbohydrates, and fat intake through the Home screen.

**Related Files:**
- lib/models/meal_model.dart — Defines the meal data structure.
- lib/services/meal_service.dart — Saves, retrieves, and deletes meals in Cloud Firestore.
- lib/providers/meal_provider.dart — Manages the meal state and calculates nutritional totals.
- lib/screens/home_screen.dart — Displays daily nutrition progress.

 ## *6. Personalized Nutrition Plan*

CalorAI uses Gemini AI through Firebase AI Logic to generate personalized daily nutrition plans based on the user's profile and nutritional goals.
The generated plan includes three main meals and one snack, with estimated calories, protein, carbohydrates, and fats for each meal.
Users can review the generated plan and choose to save it to Cloud Firestore.

**Related Files:**
- lib/services/food_ai_service.dart — Generates personalized nutrition plans using Gemini AI.
- lib/models/nutrition_plan_model.dart — Defines the nutrition plan data structure.
- lib/services/nutrition_plan_service.dart — Saves, retrieves, and deletes nutrition plans in Cloud Firestore.
- lib/providers/nutrition_plan_provider.dart — Manages nutrition plan state and generation.
- lib/screens/nutrition_plan_screen.dart — Displays generated plans and allows users to accept and save them.

## *7. AI Nutrition Coach*
CalorAI provides an AI-powered nutrition coach using Gemini AI through Firebase AI Logic. Users can ask questions about calories, macronutrients, healthy eating, and meal planning.
The coach generates responses based on the user's questions and conversation history. It also follows instructions to keep its answers focused on nutrition-related topics.

**Related Files:**
- lib/services/food_ai_service.dart — Sends user questions and conversation history to Gemini and returns the coach's response.
- lib/screens/coach_screen.dart — Provides the chat interface for interacting with the AI Nutrition Coach.**

## *8. Data Storage & Cloud Database*
CalorAI uses Cloud Firestore as its cloud database to store and retrieve user profiles, saved meals, and personalized nutrition plans.
Each user's data is stored under their own user ID, helping keep user data separated. Firebase Authentication and Firestore Security Rules are used to restrict access to the authenticated user's data.

**Related Files:**
- lib/services/user_service.dart — Manages user profile data.
- lib/services/meal_service.dart — Stores and retrieves saved meals.
- lib/services/nutrition_plan_service.dart — Stores and retrieves nutrition plans.
- lib/models/ — Contains the data models used to represent application data.

## *9. Application Navigation & User Interface*
CalorAI uses GoRouter for navigation between application screens and Riverpod for state management. The application provides a bottom navigation bar with five main sections: Home, Snap, Plan, Search, and Coach.
The application also supports light and dark themes to provide different visual appearance options.

**Related Files:**
- lib/router/app_router.dart — Defines application routes and navigation.
- lib/app.dart — Configures the main application, router, and theme settings.
- lib/theme/app_theme.dart — Defines light and dark theme styles.
- lib/screens/ — Contains the application's screens.

## *10. State Management*
CalorAI uses Riverpod to manage application state and share data between screens. Riverpod is used to manage saved meals, nutrition plans, and the application's theme settings.
When data changes, the related application state is updated so that the user interface can display the latest information.

**Related Files:**
- lib/providers/meal_provider.dart — Manages saved meals and calculates daily nutritional totals.
- lib/providers/nutrition_plan_provider.dart — Manages nutrition plan generation, loading, saving, and deletion.
- lib/app.dart — Defines the theme state provider.

## *11. Input Validation & Error Handling*
CalorAI handles errors that may occur during authentication, AI requests, food searches, and data operations. The application uses asynchronous error handling to manage failed requests and prevent unexpected interruptions.
Users receive feedback through the application's interface when certain operations fail or require attention.

**Related Files:**
- lib/services/auth_service.dart — Handles Firebase Authentication operations.
- lib/services/food_ai_service.dart — Handles AI requests and their responses.
- lib/services/nutrition_lookup_service.dart — Handles food search requests.
- lib/providers/meal_provider.dart — Manages meal data operations.
- lib/providers/nutrition_plan_provider.dart — Handles nutrition plan operations and errors.

## **Dart Concepts & Data Handling**

## *1. Null Safety & Nullable Types*
is a feature in Dart that helps prevent errors caused by using null values unexpectedly.
A nullable variable is declared using ?, which means it can contain either a value or null. A non-nullable variable must always contain a valid value.
``` dart
final DateTime? createdAt;
```
This field is nullable because a meal may not have a creation date available yet.
``` dart
createdAt: json['createdAt'] == null
    ? null
    : (json['createdAt'] as Timestamp).toDate(),
```
The code checks whether the date exists before converting it from a Firebase Timestamp into a DateTime object.
The ! Operator:
``` dart
Timestamp.fromDate(createdAt!)
```
The ! operator tells Dart that createdAt isn't null at this point.
Null Safety helps reduce null-related runtime errors and makes handling optional data safer.

## *2. Factory Constructor*
is a special type of constructor in Dart that can return an existing object or create and return an object using custom logic.
```dart
factory Meal.fromJson(Map<String, dynamic> json) {
  return Meal(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    mealType: json['mealType'] as String,
    calories: (json['calories'] as num).toDouble(),
    protein: (json['protein'] as num).toDouble(),
    carbs: (json['carbs'] as num).toDouble(),
    fats: (json['fats'] as num).toDouble(),
    createdAt: json['createdAt'] == null
        ? null
        : (json['createdAt'] as Timestamp).toDate(),
  );
}
```
provides a convenient way to create a Meal object from data stored in a Map, such as data retrieved from Cloud Firestore.

## *3. Serialization & Deserialization*
the process of converting an object into a format that can be stored or transferred, such as a Map or JSON-compatible data.
``` dart
Map<String, dynamic> toJson() {
  return {
    'id': id,
    'name': name,
    'description': description,
    'mealType': mealType,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fats': fats,
    'createdAt': createdAt == null
        ? FieldValue.serverTimestamp()
        : Timestamp.fromDate(createdAt!),
  };
} 
```
This method converts a Meal object into a Map that can be stored in Cloud Firestore.
Deserialization is the reverse process. It converts stored data, such as a Map, back into an application object.
They allow to save application data in Cloud Firestore and retrieve it in a structured Dart object format.

## **Dart Concepts & State Management**
## *1. StateNotifier & StateNotifierProvider*

StateNotifier is a Riverpod class used to manage application state. It stores data and provides methods to update that data. StateNotifierProvider exposes the notifier and its state to other parts of the application.
``` dart
class MealNotifier extends StateNotifier<List<Meal>> {
  MealNotifier() : super([]);
}

final mealProvider = StateNotifierProvider<MealNotifier, List<Meal>>((ref) {
  return MealNotifier();
}); 
```
MealNotifier manages the list of saved meals, while mealProvider makes the notifier and its state accessible throughout the application. The initial state is an empty list.

## *2. Future, Async & Await*
are Dart features used to handle asynchronous operations. Future represents a result that may become available later, async marks a function as asynchronous, and await waits for an asynchronous operation to complete before continuing execution.
``` dart
Future<void> loadMeals() async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    state = [];
    return;
  }

  state = await mealService.getMeals(user.uid);
}
```
used to retrieve saved meals from the meal service. The application first checks whether a user is logged in, then waits for the meals to load before updating the state.

## *3. AsyncValue*
is a Riverpod type used to represent the different states of an asynchronous operation, including loading, successful data, and errors.
``` dart
state = const AsyncValue.loading();

state = AsyncValue.data(plan);

state = AsyncValue.error(e, stackTrace);
```
## *4. mounted Property*
mounted is a property that indicates whether a StatefulWidget's State object is still attached to the widget tree. It helps prevent calling setState() or using the widget context after the screen has been disposed.
``` dart
if (!mounted) return;

setState(() {
  _analysisResult = result;
});
```
## **How to Run the Project**

To run CalorAI locally:

1. Clone or download the project repository.
2. Open the project in your preferred IDE, such as Android Studio or VS Code.
3. Run the following command to install the dependencies:

```bash
flutter pub get
```

4. Make sure Firebase is configured for the project.
5. Connect an emulator or physical device.
6. Run the application:

```bash
flutter run
```

