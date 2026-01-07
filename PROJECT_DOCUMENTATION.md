# 🏆 Bet On Yourself: The High-Stakes Focus App
**"Put your points where your mind is."**

## 1. 💡 The Core Concept
**Bet On Yourself** is not just another Pomodoro timer. It is a **gamified deep work platform** that introduces *risk* into the productivity equation. 

Standard focus apps rely on willpower. We rely on **Loss Aversion**. 
*   **The Wager:** Before you start working, you bet your own hard-earned points on your ability to focus for a set time (e.g., 50 minutes).
*   **The Reward:** If you succeed, you earn back your bet **plus** a profit based on the difficulty (longer sessions = exponential returns).
*   **The Penalty:** If you leave the app, check notifications, or give up, you **lose your wager immediately**.

---

## 2. 🛠️ Tech Stack & Architecture
We built this application using a modern, scalable, and reactive architecture.

*   **Framework:** [Flutter](https://flutter.dev/) (Cross-platform: Mobile, Web, Desktop)
*   **State Management:** [Bloc (Business Logic Component)](https://bloclibrary.dev/) 
    *   **HydratedBloc:** Persists the user's wallet balance locally so data isn't lost on restart.
*   **Backend & Cloud:** [Firebase](https://firebase.google.com/)
    *   **Firebase Auth:** Secure user authentication (Email/Password, Google Sign-In).
    *   **Cloud Firestore:** Real-time NoSQL database for Global Leaderboards, User Profiles, and Transaction History.
*   **UI & Animations:** 
    *   `flutter_animate`: For cinematic entrance animations and micro-interactions.
    *   `google_fonts`: Using **Syne** (Headers) and **Outfit** (Body) for a premium "Future Tech" aesthetic.
    *   `confetti`: For celebrating successful sessions.
*   **Audio:** `audioplayers` for the "Anti-Cheat" alarm system.

---

## 3. 🚀 Features Implemented

### 🔐 Authentication & Profiles
*   **Smart Login/Signup:** A clean tab-based interface for accessing the app.
*   **Dynamic Profiles:** Users can set a "Display Name" (Nickname) that instantly appears on the Global Leaderboard.
*   **Auto-Creation:** The system intelligently handles missing profile documents for returning users.

### 💰 The Economy (Wallet System)
*   **Points System:** Every user starts with a base balance.
*   **Risk/Reward Calculator:** A dynamic algorithm calculates potential wins.
    *   *Formula:* Profit scales exponentially with time. A 60-minute session pays significantly better than two 30-minute sessions, encouraging deep flow states.
*   **Transaction Log:** A detailed history page (`HistoryPage`) tracks every point won or lost, creating a "Bank Statement" for your productivity.

### ⏱️ The "Focus Mode" (Anti-Cheat Timer)
This is the heart of the application.
*   **Breathing Animation:** A soothing, pulsing ring animation helps induce a flow state.
*   **Input Blocking:** The user is locked into this screen.
*   **🛡️ The Anti-Cheat System:**
    *   We monitor `AppLifecycleState`. 
    *   **Instant Fail Trigger:** If the user minimizes the app, goes to their home screen, or switches to another app (like Instagram/TikTok), the bet is **lost instantly**.
    *   **Shame Alarm:** A loud "BEEP" alarm plays for 3 seconds to alert the user of their failure.
    *   **Red Screen of Death:** The UI shifts to a menacing red, displaying "FOCUS BROKEN".

### 🏆 Global Leaderboard
*   **Real-time Ranking:** Compete with every other user on the platform.
*   **The Podium:** A visual Gold/Silver/Bronze podium displays the top 3 Elite Focusers.
*   **Animated List:** The rest of the leaderboard slides in with a smooth animation.
*   **Auto-Avatars:** Uniquely colored avatars generated based on the user's name.

### 🎨 Premium UI/UX Design
*   **"Off-White" Aesthetic:** Moved away from dark mode to a clean, high-end "Apple-style" light theme `(#F5F5F7)`.
*   **Micro-Interactions:**
    *   Rolling numbers (slot machine effect) when points change.
    *   Haptic feedback on slider adjustments and button presses.
    *   Buttons that shimmer and breathe.

---

## 4. 📜 Development Journey

### Phase 1: The Foundation
*   Set up Flutter with `flutter_bloc`.
*   Created the basic `CounterApp` logic but repurposed it into a `WalletBloc`.
*   Built a basic Timer that could count down.

### Phase 2: The "Cyberpunk" Prototype
*   Designed a Dark Mode interface.
*   Implemented the basic betting logic (Slider for Time vs Money).
*   Added local persistence so points stayed after closing the app.

### Phase 3: Firebase Integration
*   Connected the app to a real backend.
*   Implemented "Global Leaderboards" so users weren't just playing against themselves.
*   Added Transaction Logging to Firestore.

### Phase 4: The "Apple" Redesign (Current)
*   Scrapped the dark theme for a sophisticated Light Theme.
*   Added **Google Fonts** (Syne & Outfit) for strong branding.
*   Implemented the **Hamburger Menu** navigation structure.

### Phase 5: The "Anti-Cheat" Polish
*   Implemented `WidgetsBindingObserver` to detect backgrounding.
*   Added Sound Effects and Haptics.
*   Added Confetti and "Breathing" animations.

---

## 5. 🔮 Future Roadmap (Ideas)
*   **Monetization:** "Buy Back" your streak or buying cosmetic themes for the timer.
*   **Social:** "Focus Groups" where you bet points together with friends. If one fails, everyone loses.
*   **Analytics:** Graphs showing *when* you are most productive during the day.

---
*Documentation generated by Antigravity AI*
