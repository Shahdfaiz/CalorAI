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
