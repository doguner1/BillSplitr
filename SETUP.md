# 🔑 API Keys Setup Guide

This guide explains how to configure API keys for the BillSplitr app.

## ⚠️ Security Warning

**Never commit your actual API keys to the repository!** Always use environment variables or configuration files that are excluded in `.gitignore`.

## 📋 Required API Keys

1. **Supabase URL** - Your Supabase project URL
2. **Supabase Anon Key** - Your Supabase anonymous/public key
3. **Exchange Rate API Key** (Optional) - For currency conversion

## 🚀 Setup Instructions

### Option 1: Using Xcode Build Settings (Recommended)

1. Open `BillSplitr.xcodeproj` in Xcode
2. Select the project in the navigator
3. Select the **BillSplitr** target
4. Go to the **Build Settings** tab
5. Click the **+** button and select **Add User-Defined Setting**
6. Add the following settings:

   ```
   SUPABASE_URL = https://your-project.supabase.co
   SUPABASE_ANON_KEY = eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
   ```

7. The app will automatically read these values from `Bundle.main`

### Option 2: Direct Edit (For Testing Only)

⚠️ **Only use this method for local testing. Never commit these changes!**

1. Open `BillSplitr/Utils/Constants.swift`
2. Replace the placeholder values:

   ```swift
   struct Supabase {
       static let url = "YOUR_SUPABASE_URL_HERE"
       static let anonKey = "YOUR_SUPABASE_ANON_KEY_HERE"
   }
   ```

### Option 3: Using Info.plist

1. Create or edit `Info.plist` in your project
2. Add the following keys:

   ```xml
   <key>SUPABASE_URL</key>
   <string>https://your-project.supabase.co</string>
   <key>SUPABASE_ANON_KEY</key>
   <string>eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...</string>
   ```

3. Add `Info.plist` to `.gitignore` if it contains secrets

## 🔍 Getting Your Supabase Credentials

1. Go to [Supabase Dashboard](https://app.supabase.com)
2. Select your project (or create a new one)
3. Go to **Settings** → **API**
4. Copy:
   - **Project URL** → Use as `SUPABASE_URL`
   - **anon/public key** → Use as `SUPABASE_ANON_KEY`

## ✅ Verification

After setting up your API keys, verify the configuration:

1. Build and run the app
2. Try to sign up or log in
3. If authentication works, your keys are configured correctly!

## 🔒 Security Best Practices

1. **Use environment variables** for CI/CD pipelines
2. **Never commit** actual keys to git
3. **Rotate keys** if they're accidentally exposed
4. **Use service role keys** only on the backend (never in mobile apps)
5. **Enable RLS** (Row Level Security) on all Supabase tables

## 🐛 Troubleshooting

### "Invalid API key" error
- Check that you copied the full key (they're long!)
- Ensure there are no extra spaces or line breaks
- Verify you're using the **anon/public** key, not the service role key

### "Could not connect to Supabase" error
- Check your internet connection
- Verify the Supabase URL is correct
- Check if your Supabase project is active

### Build errors
- Clean build folder: `Cmd + Shift + K`
- Clean derived data: `Cmd + Option + Shift + K`
- Restart Xcode

## 📚 Additional Resources

- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Swift SDK](https://github.com/supabase/supabase-swift)
- [Supabase Security Best Practices](https://supabase.com/docs/guides/platform/security)

