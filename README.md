🍅 Tomato Doctor
AI-Powered Tomato Leaf Disease Detection App

Tomato Doctor is a Flutter-based mobile application that uses Deep Learning (DenseNet121) to detect tomato leaf diseases from images and provides diagnosis, symptoms, treatment, and prevention guidance.
The app is designed for farmers, students, and researchers and works offline using a TensorFlow Lite model.

📱 Features

📸 Image-based Disease Detection (Camera & Gallery)

🧠 Deep Learning Model (DenseNet121)

🚫 Invalid Image Detection using confidence thresholding

📊 Prediction Confidence Visualization

🩺 Detailed Diagnosis Information

Disease Name

Symptoms

Recommended Cure

Prevention Tips

🌱 Healthy Plant Detection

⚡ Fast & Offline Inference (TFLite)

🎨 Clean & User-Friendly UI

🧠 Machine Learning Details

Model Architecture: DenseNet121

Dataset: PlantVillage Tomato Leaf Dataset

Number of Classes: 10

Frameworks Used:

TensorFlow / Keras (Training)

TensorFlow Lite (Deployment)

Out-of-Distribution Handling:

Confidence Thresholding (Rejects non-tomato images)

If prediction confidence < 85%, the app shows “Invalid Input Image”.

🗂️ Project Structure
tomato/
├── android/
├── ios/
├── lib/
│   ├── home_screen.dart
│   ├── disease_data.dart
│   └── main.dart
├── assets/
│   ├── tomato_disease_model.tflite
│   └── labels.txt
├── pubspec.yaml
└── README.md

📊 Disease Knowledge Base

Each disease includes:

Disease Name

Symptoms

Cure / Treatment

Prevention Guidelines

Severity Level

Disease Type (Fungal / Bacterial / Viral / Healthy)

All information is stored locally in disease_data.dart for offline access.

🚀 How to Run the App
1️⃣ Clone the Repository
git clone https://github.com/zahid718865/Tomato-Doctor.git
cd Tomato-Doctor

2️⃣ Install Dependencies
flutter pub get

3️⃣ Run on Emulator or Device
flutter run


📱 Recommended: Test on a real Android device for best camera performance.

⚠️ Important Notes

The app works only for tomato leaf images

Non-leaf or irrelevant images are automatically rejected

Good lighting and clear leaf images give best results

🎓 Academic Use

This project is suitable for:

Machine Learning Projects

Deep Learning Lab

Mobile Application Development

Agricultural AI Research

Final Year / Semester Projects

🔮 Future Improvements

🌍 Multi-language support (Bangla / English)

🔍 Disease region highlighting (Grad-CAM)

🗃️ Prediction history

📈 Disease severity tracking

☁️ Cloud-based model updates

👨‍💻 Developer

Zahid Hasan
🎓 CSE Student
🔗 GitHub: zahid718865

📜 License

This project is for educational and research purposes only.
