# AI Student Exam Score Predictor (Flutter + TensorFlow Lite)

An offline, on-device Machine Learning mobile application built with **Flutter** and **TensorFlow Lite (TFLite)** that predicts a student's final exam score based on daily study hours, attendance percentage, and previous exam performance.

Developed by **Aqib Mehmood** (Department of Computer Science, KICSIT) for **Mobile App Development — Assignment No. 2 (AI-Based Mini Application Development)**, referencing [NumberGuessingAppTflite](https://github.com/Uzair390-Del/NumberGuessingAppTflite.git) for on-device TFLite inference architecture.

---

## Project Overview & Objectives

- **On-Device Machine Learning:** Demonstrates how a trained neural network regression model (`.tflite`) can be embedded directly inside a mobile application without relying on cloud servers or internet connectivity.
- **Multi-Variable Exam Prediction:** Takes three academic inputs from the user—**Daily Study Hours**, **Attendance Percentage**, and **Previous Exam Score**—and predicts the expected **Final Exam Score** (`0–100`).
- **Low-Latency & Privacy-Preserving:** All tensor computations execute locally on the mobile device's CPU via the TensorFlow Lite C++ runtime, ensuring zero network delay and complete user data privacy.

---

## Key Features

- **100% Offline Inference:** Works completely without an internet connection.
- **Real-Time Model Status Indicator:** Displays whether `exam_score_model.tflite` has been successfully loaded into memory at startup.
- **Input Validation:** Validates user inputs for empty fields, non-numeric text, and realistic numeric ranges (`0–24` hours, `0–100%` attendance, `0–100` score) before running inference.
- **Instant Result Card:** Displays the predicted score rounded to two decimal places along with an academic pass/improvement status indicator.
- **Lightweight Model Footprint:** The compiled `.tflite` FlatBuffer model is under 5 KB, keeping the APK size minimal.

---

## Model Architecture & Workflow

1. **Dataset & Training (Python + TensorFlow/Keras):**
   - Trained on 1,000 synthetic student academic records following a weighted regression relationship across Study Hours, Attendance Percentage, and Previous Exam Score.
   - **Network Architecture:** `Input(shape=(3,)) -> Dense(16, ReLU) -> Dense(8, ReLU) -> Dense(1)`
   - **Optimization:** Trained using the Adam optimizer (`lr = 0.01`) and Mean Squared Error (`MSE`) loss function.
2. **TFLite Conversion:**
   - Converted from a Keras model to a binary FlatBuffer file (`exam_score_model.tflite`) using `tf.lite.TFLiteConverter.from_keras_model(model)`.
3. **Mobile Integration (`tflite_flutter`):**
   - **Model Loading:** `Interpreter.fromAsset('assets/exam_score_model.tflite')` loads the model into RAM inside `initState()`.
   - **Input Tensor (`[1, 3]`):** User inputs are structured as a 2D `Float32` tensor `[[studyHours, attendance, prevScore]]`.
   - **Output Buffer (`[1, 1]`):** Pre-allocated output buffer `[[0.0]]` receives the predicted score from `_interpreter.run(input, output)`, which is then clamped between `0.0` and `100.0`.

---

## Project Structure

```text
exam_predictor_app/
├── android/
│   └── app/
│       └── build.gradle.kts        # Configured with noCompress += "tflite"
├── assets/
│   └── exam_score_model.tflite     # Pre-trained TensorFlow Lite regression model
├── lib/
│   └── main.dart                   # Material 3 UI, validation, and TFLite Interpreter logic
├── pubspec.yaml                    # Flutter dependencies and asset declarations
└── README.md                       # Project documentation
