# 🚀 Quick Setup Guide - Gemini Hair Transfer

## Steps to Get Started (5 minutes)

### 1️⃣ Get Your Gemini API Key

1. Open browser and go to: **https://aistudio.google.com/app/apikey**
2. Sign in with your Google account
3. Click **"Get API Key"** or **"Create API Key"**
4. Copy the API key (looks like: `AIza...`)

### 2️⃣ Add API Key to Your App

Open this file: `lib/config/app_config.dart`

Find this line:
```dart
static const String geminiApiKey = 'YOUR_GEMINI_API_KEY_HERE';
```

Replace with your actual key:
```dart
static const String geminiApiKey = 'AIzaSyD...your-actual-key-here';
```

### 3️⃣ Run Your App

```bash
flutter pub get
flutter run
```

### 4️⃣ Test the Feature

Two ways to test:

**Option A: Try Hair Style Screen**
- Open app → Home screen
- Tap "Try Hair Style" button
- Upload your photo
- Upload a hairstyle reference image
- Tap "Try This Hairstyle"
- Wait 10-20 seconds for AI magic! ✨

**Option B: Camera with Filters**
- Open app → Camera Filter screen
- Select a hairstyle from the bottom carousel
- Take a photo
- AI will automatically apply the hairstyle

## ✅ You're Done!

That's it! Your Gemini Nano Banana integration is ready.

## 🆘 Need Help?

**Problem: "Please configure your Gemini API key"**
- Go back to step 2, make sure API key is correct

**Problem: "Failed to process hairstyle"**
- Check your internet connection
- Verify API key is active (visit AI Studio)
- Try with smaller images

**Problem: Takes too long**
- Normal: 10-30 seconds per request
- First request might be slower
- Large images take longer

## 📱 What Changed in Your App?

✅ New AI service: `lib/services/ai/gemini_hair_transfer_service.dart`
✅ Updated: Try Hair Style screen with AI processing
✅ Updated: Camera Filter result screen with Gemini
✅ New config: `lib/config/app_config.dart`
✅ Documentation: `GEMINI_IMPLEMENTATION.md`

## 🎯 Next Steps

- [ ] Get API key from Google AI Studio
- [ ] Add key to `app_config.dart`
- [ ] Run `flutter pub get`
- [ ] Test with your photos
- [ ] Share amazing results! 🎉

---

**Questions?** Check the detailed guide: `GEMINI_IMPLEMENTATION.md`
