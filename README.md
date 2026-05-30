# 🛡️ SafeHer - Women Safety App

## 📁 Project Structure

```
women_safety_app/
│
├── lib/
│   ├── main.dart                          ← App entry point
│   │
│   ├── constants/
│   │   ├── app_colors.dart                ← All colors
│   │   ├── app_strings.dart               ← All text
│   │   └── app_theme.dart                 ← App theme
│   │
│   ├── models/
│   │   ├── user_model.dart                ← User data structure
│   │   ├── complaint_model.dart           ← Complaint data structure
│   │   └── chat_message_model.dart        ← Chat message structure
│   │
│   ├── services/
│   │   ├── auth_service.dart              ← Firebase login/register
│   │   ├── location_service.dart          ← GPS location
│   │   ├── sos_service.dart               ← SOS emergency trigger
│   │   ├── complaint_service.dart         ← File & fetch complaints
│   │   └── chatbot_service.dart           ← AI chatbot (Claude API)
│   │
│   ├── widgets/
│   │   ├── custom_button.dart             ← Reusable button
│   │   ├── custom_textfield.dart          ← Reusable text input
│   │   ├── feature_card.dart              ← Home screen cards
│   │   └── sos_button.dart                ← Pulsing SOS button
│   │
│   └── screens/
│       ├── splash/splash_screen.dart      ← Loading screen
│       ├── auth/
│       │   ├── login_screen.dart          ← Login page
│       │   └── register_screen.dart       ← Register page
│       ├── home/home_screen.dart          ← Main home page
│       ├── helpline/helpline_screen.dart  ← Emergency helplines
│       ├── tracking/tracking_screen.dart  ← Live GPS map
│       ├── chatbot/chatbot_screen.dart    ← AI assistant chat
│       ├── complaint/
│       │   ├── complaint_screen.dart      ← File a complaint
│       │   └── my_complaints_screen.dart  ← View my complaints
│       └── contacts/
│           └── trusted_contacts_screen.dart ← Manage SOS contacts
│
├── android/
│   ├── app/
│   │   ├── build.gradle                   ← Firebase plugin setup
│   │   ├── google-services.json           ← ⚠️ YOU MUST ADD THIS
│   │   └── src/main/
│   │       └── AndroidManifest.xml        ← All permissions
│   └── build.gradle                       ← Root gradle config
│
└── pubspec.yaml                           ← All dependencies
```

---

## 🚀 Step-by-Step Setup Guide

### STEP 1: Create the Flutter Project

Open Git Bash and run:

```bash
flutter create women_safety_app
cd women_safety_app
```

Then **copy all the files** from this zip into that folder (replace existing files).

---

### STEP 2: Set Up Firebase

1. Go to **https://console.firebase.google.com**
2. Click **"Add project"** → name it `SafeHer`
3. Click **"Add app"** → choose **Android**
4. Enter package name: `com.example.women_safety_app`
5. Click **Register app**
6. **Download** the `google-services.json` file
7. Put it inside: `android/app/google-services.json`

#### Enable Firebase Services:
- Go to **Authentication** → Enable **Email/Password**
- Go to **Firestore Database** → Create database (start in test mode)
- Go to **Storage** → Get started (for complaint images)

#### Firestore Security Rules (for test):
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

### STEP 3: Add Your AI API Key

Open `lib/services/chatbot_service.dart` and replace:

```dart
static const String _apiKey = 'YOUR_ANTHROPIC_API_KEY';
```

Get your key from: **https://console.anthropic.com**

---

### STEP 4: Create assets folder

```bash
mkdir -p assets/images
```

---

### STEP 5: Install Dependencies

```bash
flutter pub get
```

---

### STEP 6: Run the App

```bash
flutter run
```

---

## 📱 Features

| Feature | Description |
|---------|-------------|
| 🔐 Login/Register | Firebase email authentication |
| 🆘 SOS Button | Hold to send location to trusted contacts via SMS |
| 📞 Helplines | Tap to call Women Helpline, Police, Ambulance, Cyber Crime etc. |
| 🗺️ Live Tracking | Real-time GPS map (OpenStreetMap, no API key needed) |
| 🤖 AI Chatbot | Claude AI for safety advice, health questions, legal rights |
| 📝 File Complaint | Report harassment with type, description, location, photo |
| 📋 My Complaints | View all past complaints and their status |
| 👥 Trusted Contacts | Add up to 5 contacts who get SOS alerts |

---

## ⚠️ Common Issues

**"google-services.json not found"**
→ Download it from Firebase Console and put it in `android/app/`

**"minSdk" error**
→ Make sure `minSdk 23` is set in `android/app/build.gradle`

**Location not working**
→ Enable GPS on your phone and accept location permission

**Chat not working**
→ Add your Anthropic API key in `chatbot_service.dart`

---

## 🔧 Android Studio Setup (Android 2025.2.1)

1. Open Android Studio
2. Click **"Open"** → select the `women_safety_app` folder
3. Wait for Gradle sync to finish
4. Connect your Android phone (enable Developer Mode + USB Debugging)
5. Click the **Run ▶** button

---

Made with ❤️ for women's safety
