// Firebase configuration for QuestUp Web
// Credentials loaded from environment at build time for security
// During development: flutter run -d chrome
// For production: set FIREBASE_API_KEY, FIREBASE_AUTH_DOMAIN, etc. in .env or build environment

const firebaseConfig = {
  apiKey: window.env?.FIREBASE_API_KEY || "",
  authDomain: window.env?.FIREBASE_AUTH_DOMAIN || "",
  projectId: window.env?.FIREBASE_PROJECT_ID || "",
  storageBucket: window.env?.FIREBASE_STORAGE_BUCKET || "",
  messagingSenderId: window.env?.FIREBASE_MESSAGING_SENDER_ID || "",
  appId: window.env?.FIREBASE_APP_ID || "",
  measurementId: window.env?.FIREBASE_MEASUREMENT_ID || ""
};
