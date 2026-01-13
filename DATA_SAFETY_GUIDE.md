# Data Safety Section - Play Console Guide

This guide will help you complete the **Data Safety** section in Google Play Console.

## 📍 Where to Find It

1. Go to [Google Play Console](https://play.google.com/console)
2. Select your app: **Invoice Pro**
3. Navigate to: **Policy** → **App content** → **Data safety**

---

## 📋 Data Safety Form Answers

### Section 1: Data Collection and Sharing

#### Does your app collect or share any of the required user data types?

**Answer: YES**

---

### Section 2: Data Types Collected

#### ✅ **Personal Information**

**1. Name**
- **Collected?** ✅ YES
- **Purpose:** App functionality
- **Data Type:** Personal info
- **Optional or Required?** Optional (user can skip)
- **Shared with third parties?** ✅ YES (Firebase/Google)
- **Ephemeral or Persistent?** Persistent
- **Encrypted in transit?** ✅ YES
- **Encrypted at rest?** ✅ YES

**2. Email Address**
- **Collected?** ✅ YES (if using Firebase Auth)
- **Purpose:** Account management, app functionality
- **Data Type:** Personal info
- **Optional or Required?** Optional (only if using cloud sync)
- **Shared with third parties?** ✅ YES (Firebase/Google)
- **Ephemeral or Persistent?** Persistent
- **Encrypted in transit?** ✅ YES
- **Encrypted at rest?** ✅ YES

#### ✅ **Financial Information**

**3. Purchase History / Transaction Data**
- **Collected?** ✅ YES
- **Purpose:** App functionality
- **Data Type:** Financial info
- **What data:** Invoice amounts, payment status, client information
- **Optional or Required?** Required (core app functionality)
- **Shared with third parties?** ✅ YES (Firebase/Google - for cloud sync)
- **Ephemeral or Persistent?** Persistent
- **Encrypted in transit?** ✅ YES
- **Encrypted at rest?** ✅ YES
- **User can request deletion?** ✅ YES

#### ✅ **Files and Documents**

**4. Files and Documents**
- **Collected?** ✅ YES
- **Purpose:** App functionality
- **Data Type:** Files and docs
- **What data:** Generated PDF invoices, backup files
- **Optional or Required?** Required (core app functionality)
- **Shared with third parties?** ✅ YES (Firebase Storage - for cloud backup)
- **Ephemeral or Persistent?** Persistent
- **Encrypted in transit?** ✅ YES
- **Encrypted at rest?** ✅ YES
- **User can request deletion?** ✅ YES

#### ✅ **Device or Other IDs**

**5. Device ID**
- **Collected?** ✅ YES
- **Purpose:** App functionality, Analytics
- **Data Type:** Device or other IDs
- **What data:** Device identifier (hashed) for user identification
- **Optional or Required?** Required (for device-based user ID)
- **Shared with third parties?** ✅ YES (Firebase/Google)
- **Ephemeral or Persistent?** Persistent
- **Encrypted in transit?** ✅ YES
- **Encrypted at rest?** ✅ YES

---

### Section 3: Data Sharing

#### Does your app share collected data with third parties?

**Answer: YES**

#### Third Parties:

**1. Google (Firebase)**
- **Purpose:** 
  - Cloud storage and synchronization
  - User authentication
  - Analytics
- **Data Shared:**
  - Business information
  - Invoice data
  - Client information
  - User authentication data
  - Device identifiers
- **Privacy Policy:** [Google Privacy Policy](https://policies.google.com/privacy)

---

### Section 4: Data Security

#### How do you handle user data?

**Answer the following:**

1. **Is data encrypted in transit?** ✅ YES
   - All data transmitted via HTTPS/TLS

2. **Is data encrypted at rest?** ✅ YES
   - Firebase encrypts data at rest

3. **Can users request data deletion?** ✅ YES
   - Users can delete their data through the app
   - Cloud data can be deleted by disabling sync

4. **Data retention policy:**
   - Data stored until user deletes it
   - No automatic deletion
   - Users control their data

---

### Section 5: Data Collection Practices

#### Collection Practices:

1. **Is data collection optional?**
   - **Local data:** Required for app functionality
   - **Cloud sync:** Optional (user can choose not to use)

2. **Data collection purposes:**
   - ✅ App functionality (required)
   - ✅ Account management (optional - only if using cloud sync)
   - ✅ Analytics (optional - Firebase Analytics)

3. **User controls:**
   - ✅ Users can disable cloud sync
   - ✅ Users can delete their data
   - ✅ Users can export their data
   - ✅ App lock feature for security

---

### Section 6: Data Safety Labels

Based on your answers, Play Store will show:

**Data Collected:**
- ✅ Personal info (name, email)
- ✅ Financial info (invoices, transactions)
- ✅ Files and docs (PDF invoices)
- ✅ Device ID

**Data Shared:**
- ✅ Shared with Google (Firebase)

**Security Practices:**
- ✅ Encrypted in transit
- ✅ Encrypted at rest
- ✅ Users can request deletion

---

## 📝 Sample Data Safety Description

You can use this description in your app listing:

> **Data Safety:**
> 
> Invoice Pro collects and stores your invoice data, client information, and business details to provide core app functionality. This data is stored locally on your device and optionally synced to Firebase (Google) cloud storage if you enable cloud sync.
> 
> **Data Collection:**
> - Business and client information (name, address, contact details)
> - Invoice data (amounts, items, payment status)
> - Generated PDF invoices
> - Device identifier (for app functionality)
> 
> **Data Sharing:**
> - Data is shared with Google (Firebase) only if you enable cloud sync
> - Firebase is used for cloud storage and authentication
> 
> **Security:**
> - All data is encrypted in transit (HTTPS)
> - Cloud data is encrypted at rest
> - You can delete your data at any time
> - App lock feature protects your data
> 
> **Your Control:**
> - Cloud sync is optional
> - You can export your data
> - You can delete your data anytime
> 
> See our [Privacy Policy](YOUR_PRIVACY_POLICY_URL) for more details.

---

## ✅ Checklist

Before submitting, ensure:

- [ ] All data types are declared
- [ ] All third-party sharing is disclosed
- [ ] Security practices are accurately described
- [ ] User controls are clearly stated
- [ ] Privacy policy URL is provided
- [ ] All answers are accurate and truthful

---

## 🚨 Important Notes

1. **Be Accurate:** Only declare what you actually collect
2. **Be Complete:** Don't omit any data collection
3. **Be Clear:** Use simple language
4. **Update Regularly:** Update if you add new data collection

---

## 📞 Need Help?

- [Google Play Data Safety Help](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Data Safety Best Practices](https://support.google.com/googleplay/android-developer/answer/10787469)

---

**Complete this form carefully - incorrect information can lead to app rejection or removal!**
