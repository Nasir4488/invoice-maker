# 🚀 GitHub Pages Setup Guide

Follow these steps to host your privacy policy on GitHub Pages:

---

## Step 1: Create GitHub Repository

1. Go to [GitHub.com](https://github.com) and sign in (or create an account)
2. Click the **+** icon in the top right → **New repository**
3. Repository settings:
   - **Name**: `invoice-pro-privacy` (or any name you like)
   - **Description**: Privacy Policy and Terms of Service for Invoice Pro
   - **Visibility**: ✅ **Public** (required for free GitHub Pages)
   - **Initialize**: ❌ Don't check any boxes
4. Click **Create repository**

---

## Step 2: Upload Files to GitHub

You have two options:

### Option A: Using GitHub Web Interface (Easiest)

1. After creating the repository, you'll see a page with setup instructions
2. Scroll down and click **uploading an existing file**
3. Drag and drop these files from your `public` folder:
   - `privacy-policy.html`
   - `terms-of-service.html`
   - `README.md` (optional, already created)
4. Scroll down, write commit message: `Add privacy policy and terms of service`
5. Click **Commit changes**

### Option B: Using Git Command Line

Open terminal and run:

```bash
cd /Users/nasirkhan/Documents/invoice_maker/public

# Initialize git
git init

# Add files
git add privacy-policy.html terms-of-service.html README.md

# Commit
git commit -m "Add privacy policy and terms of service"

# Add remote (replace YOUR_USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/invoice-pro-privacy.git

# Push to GitHub
git branch -M main
git push -u origin main
```

**Replace `YOUR_USERNAME` with your actual GitHub username!**

---

## Step 3: Enable GitHub Pages

1. Go to your repository on GitHub
2. Click **Settings** (top right, in the repository menu)
3. Scroll down to **Pages** in the left sidebar
4. Under **Source**, select:
   - **Deploy from a branch**
   - **Branch**: `main`
   - **Folder**: `/ (root)`
5. Click **Save**

---

## Step 4: Get Your URL

GitHub will provide your URL (may take 1-2 minutes to deploy):

```
https://YOUR_USERNAME.github.io/invoice-pro-privacy/privacy-policy.html
```

**Replace `YOUR_USERNAME` with your actual GitHub username!**

---

## Step 5: Use in Play Console

1. Go to [Google Play Console](https://play.google.com/console)
2. Select your app: **Invoice Pro**
3. Navigate to: **Policy** → **App content**
4. Find **Privacy Policy** section
5. Enter your URL:
   ```
   https://YOUR_USERNAME.github.io/invoice-pro-privacy/privacy-policy.html
   ```
6. Click **Save**

---

## ✅ Verify It Works

Open your URL in a browser:
```
https://YOUR_USERNAME.github.io/invoice-pro-privacy/privacy-policy.html
```

You should see your privacy policy displayed! ✅

---

## 🔄 Updating Privacy Policy

When you need to update the privacy policy:

### Option A: GitHub Web Interface
1. Go to your repository
2. Click on `privacy-policy.html`
3. Click the **pencil icon** (Edit)
4. Make your changes
5. Click **Commit changes**

### Option B: Git Command Line
```bash
cd /Users/nasirkhan/Documents/invoice_maker/public

# Edit privacy-policy.html with your changes
# Then commit and push

git add privacy-policy.html
git commit -m "Update privacy policy"
git push
```

Changes will be live in 1-2 minutes! ✅

---

## 📝 Quick Reference

**Repository URL:**
```
https://github.com/YOUR_USERNAME/invoice-pro-privacy
```

**Privacy Policy URL:**
```
https://YOUR_USERNAME.github.io/invoice-pro-privacy/privacy-policy.html
```

**Terms of Service URL:**
```
https://YOUR_USERNAME.github.io/invoice-pro-privacy/terms-of-service.html
```

---

## 🆘 Troubleshooting

### "404 Not Found" after enabling Pages
- Wait 1-2 minutes for GitHub to deploy
- Check that files are in the root directory (not in a subfolder)
- Verify the repository is **Public** (not Private)

### Can't see Settings → Pages
- Make sure you're the repository owner
- Repository must be Public (or upgrade to GitHub Pro)

### Changes not appearing
- GitHub Pages can take 1-2 minutes to update
- Clear your browser cache
- Check repository Settings → Pages for deployment status

---

## ✅ Checklist

- [ ] Created GitHub repository (Public)
- [ ] Uploaded `privacy-policy.html`
- [ ] Uploaded `terms-of-service.html`
- [ ] Enabled GitHub Pages (Settings → Pages)
- [ ] Got your URL
- [ ] Verified URL works in browser
- [ ] Added URL to Play Console

---

**Your privacy policy is ready to host on GitHub Pages! 🚀**
