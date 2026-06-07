const admin = require('firebase-admin');

// Initialize Firebase Admin
// Option 1: Using service account JSON file
// const serviceAccount = require('../../serviceAccountKey.json');

// Option 2: Using environment variable (recommended for production)
let firebaseApp;

if (!admin.apps.length) {
  if (process.env.FIREBASE_SERVICE_ACCOUNT) {
    const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);
    firebaseApp = admin.initializeApp({
      credential: admin.credential.cert(serviceAccount),
    });
  } else {
    // For local dev: place serviceAccountKey.json in backend root
    try {
      const serviceAccount = require('../../serviceAccountKey.json');
      firebaseApp = admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });
    } catch (e) {
      console.error('❌ Firebase serviceAccountKey.json not found!');
      console.error('👉 Download it from Firebase Console > Project Settings > Service Accounts');
      process.exit(1);
    }
  }
}

const db = admin.firestore();

module.exports = { db };
