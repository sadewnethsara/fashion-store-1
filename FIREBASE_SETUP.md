# Firebase Setup — Fashion Store

## 1. Create Firebase project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a project (or use an existing one)
3. Enable **Authentication** → Email/Password sign-in
4. Create **Firestore Database** (production mode; deploy rules below)
5. Create **Storage** bucket

## 2. Link Flutter app

From the project root:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates `lib/firebase_options.dart` and platform config files (`google-services.json`, `GoogleService-Info.plist`).

## 3. Deploy security rules

```bash
npx -y firebase-tools@latest login
npx -y firebase-tools@latest use --add YOUR_PROJECT_ID
npx -y firebase-tools@latest deploy --only firestore:rules,firestore:indexes,storage
```

## 4. Admin account

Register with an email ending in **`@admin.com`** (e.g. `nismal@admin.com`).

- That user is marked `isAdmin: true` in Firestore
- On login they are redirected to the **Admin Panel** (not the shopper app)
- Regular users never see admin UI

Create the admin user in the app via **Register**, or in Firebase Console → Authentication.

## 5. Seed products (optional)

Add documents to the `products` collection from the Admin Panel, or import sample data in Firestore Console.

## 6. Firestore structure

| Collection | Document | Fields |
|------------|----------|--------|
| `users` | `{uid}` | name, email, address, phone, isAdmin, photoUrl? |
| `users/{uid}/cart` | `{productId}` | productId, quantity |
| `products` | auto-id | name, description, price, category, imageUrl, images, rating, reviews, createdAt |
| `orders` | `{orderId}` | userId, items[], totalPrice, deliveryDetails, status, date, createdAt |

## 7. Android Gradle (if not applied by FlutterFire)

In `android/settings.gradle.kts` plugins block add:

```kotlin
id("com.google.gms.google-services") version "4.4.2" apply false
```

In `android/app/build.gradle.kts` plugins block add:

```kotlin
id("com.google.gms.google-services")
```
