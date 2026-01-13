#!/bin/bash

# Final Push Script - After Creating Personal Access Token

echo "🚀 Pushing to GitHub..."
echo ""
echo "📋 Repository: https://github.com/Nasir4488/invoice-maker.git"
echo ""

cd /Users/nasirkhan/Documents/invoice_maker

echo "📤 Pushing to GitHub..."
echo ""
echo "⚠️  When prompted:"
echo "   Username: Nasir4488"
echo "   Password: Paste your Personal Access Token (not GitHub password)"
echo ""

git push -u origin main

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Success! Files pushed to GitHub"
    echo ""
    echo "📝 Next Steps:"
    echo "1. Go to: https://github.com/Nasir4488/invoice-maker"
    echo "2. Click Settings → Pages"
    echo "3. Source: Deploy from a branch"
    echo "4. Branch: main, Folder: / (root) or /public"
    echo "5. Click Save"
    echo ""
    echo "🌐 Your Privacy Policy URL will be:"
    echo "   If root: https://nasir4488.github.io/invoice-maker/privacy-policy.html"
    echo "   If /public: https://nasir4488.github.io/invoice-maker/public/privacy-policy.html"
    echo ""
else
    echo ""
    echo "❌ Error: Authentication failed"
    echo ""
    echo "💡 Create Personal Access Token at:"
    echo "   https://github.com/settings/tokens"
    echo ""
fi
