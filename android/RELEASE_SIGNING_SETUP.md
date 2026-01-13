# Android Release Signing Setup

This guide will help you set up release signing for your Android app before publishing to Google Play Store.

## ⚠️ Important
**DO NOT commit your keystore file or key.properties to version control!** These files contain sensitive information.

## Step 1: Generate a Keystore

Run this command in your terminal:

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

You'll be prompted to enter:
- A password for the keystore
- Your name and organizational information
- A password for the key alias

**Important:** Save these passwords securely! You'll need them later.

## Step 2: Create key.properties File

1. Copy the example file:
   ```bash
   cd android
   cp key.properties.example key.properties
   ```

2. Edit `key.properties` and fill in your actual values:
   ```properties
   storePassword=your_keystore_password
   keyPassword=your_key_password
   keyAlias=upload
   storeFile=../upload-keystore.jks
   ```

   **Note:** Update the `storeFile` path to point to your actual keystore location.

## Step 3: Verify .gitignore

Make sure `android/key.properties` and `*.jks` files are in your `.gitignore` file (they should be already).

## Step 4: Build Release APK

Once configured, you can build a release APK:

```bash
flutter build apk --release
```

Or build an App Bundle for Play Store:

```bash
flutter build appbundle --release
```

## Step 5: Backup Your Keystore

**CRITICAL:** Backup your keystore file and passwords in a secure location. If you lose them, you won't be able to update your app on Google Play Store!

## Troubleshooting

### Error: "Keystore file not found"
- Check that the `storeFile` path in `key.properties` is correct
- Use relative paths from the `android` directory

### Error: "Wrong password"
- Double-check your keystore and key passwords
- Make sure there are no extra spaces in `key.properties`

### For Testing Without Keystore
If `key.properties` doesn't exist, the build will use debug signing (for testing only). This is NOT suitable for Play Store release.

## Additional Resources

- [Flutter Android Signing Guide](https://docs.flutter.dev/deployment/android#signing-the-app)
- [Google Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756)
