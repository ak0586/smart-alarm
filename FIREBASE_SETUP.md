# Firebase Setup Guide — Smart Alarm ⏰

This document provides step-by-step instructions for configuring Firebase to support the **Smart Alarm** application.

---

## 1. Firebase Console Setup

1. Open the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add project** and follow the prompts to create a new project named `smart-alarm`.
3. In the project dashboard, add an **Android App**:
   - **Android package name**: `com.kyvronix.smartAlarm`
   - **App nickname**: Smart Alarm Android
4. Download the `google-services.json` file.
5. Move the downloaded `google-services.json` into your local project directory at:
   `android/app/google-services.json`
6. (Optional) For release builds, you will need to add your SHA-1 fingerprint (required for Google Sign-In or Phone Auth, though not strictly required for standard Email/Password authentication).

---

## 2. Enable Authentication Providers

1. In the left-hand navigation pane, click on **Build** > **Authentication**.
2. Click **Get Started**.
3. Under the **Sign-in method** tab, click **Email/Password**.
4. Enable **Email/Password** (keep *Email link (passwordless sign-in)* disabled).
5. Click **Save**.

---

## 3. Initialize Cloud Firestore

1. In the left-hand navigation pane, click on **Build** > **Firestore Database**.
2. Click **Create database**.
3. Select your Database Location (e.g. `us-central1` or close to your users).
4. Choose **Start in test mode** initially (we will replace the security rules below).
5. Click **Create**.

---

## 4. Firestore Security Rules

To ensure production-grade security, replace the default Firestore rules with the following. These rules restrict read/write access so users can only view, create, edit, or delete their own data.

Copy and paste these rules into the **Rules** tab in the Firebase console:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
  
    // Helper function to check if the user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }

    // Helper function to check if the document belongs to the authenticated user
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }

    // Rules for user preferences/settings
    match /users/{userId} {
      allow read, write: if isOwner(userId);
    }

    // Rules for alarms
    match /users/{userId}/alarms/{alarmId} {
      allow read, write: if isOwner(userId);
    }

    // Rules for FCM tokens
    match /users/{userId}/tokens/{token} {
      allow read, write: if isOwner(userId);
    }
  }
}
```

Click **Publish** to apply these rules.

---

## 5. Firestore Indexes

The application performs queries to retrieve alarms ordered by creation time:
- Collection path: `/users/{userId}/alarms`
- Query filter: `userId` (implicit via parent document subcollection)
- Query ordering: `createdAt desc`

Since subcollection queries within a specific parent document do not require composite indexes across different roots, single-field indexes are sufficient. However, if you perform group queries or composite queries filtering on `enabled` and sorting by `createdAt`, you must define the following index:

### Composite Index Configuration
- **Collection ID**: `alarms` (Scope: Collection)
- **Fields**:
  - `enabled` (Ascending)
  - `createdAt` (Descending)
- **Status**: Enabled

---

## 6. Push Notifications (FCM) Configuration

The application includes FCM integration scaffolded in the app lifecycle. If you plan to trigger server-side push notifications (e.g. to sync devices or trigger remote alarms):

1. Enable **Cloud Messaging** in the Firebase settings:
   - Go to **Project Settings** > **Cloud Messaging** tab.
   - Enable the Cloud Messaging API (Legacy) or configure the Firebase Cloud Messaging API (V1).
2. The client app automatically requests permissions and registers token updates.
3. Save the FCM token to Firestore if you wish to target devices individually:
   - Collection path: `/users/{userId}/tokens/{tokenId}`
   - Fields: `token: "FCM_TOKEN_STRING"`, `platform: "android"`, `updatedAt: Timestamp`.
