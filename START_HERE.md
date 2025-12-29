# 🚀 START YOUR STRAVA DASHBOARD

Everything is set up! Follow these simple steps:

## ✅ What's Already Done:
- ✅ PostgreSQL is installed and running
- ✅ Database "strava_dashboard" is created
- ✅ Backend dependencies installed
- ✅ Frontend dependencies installed
- ✅ Configuration files ready

## 🔑 STEP 1: Get Strava API Credentials (5 minutes)

1. **Go to Strava API Settings:**
   - Open: https://www.strava.com/settings/api
   - Log in with your Strava account

2. **Create Your Application:**
   - Click "Create an App" (or use existing)
   - Fill in:
     - **Application Name**: My Strava Dashboard
     - **Category**: Training
     - **Website**: http://localhost:3000
     - **Authorization Callback Domain**: localhost
   - Click "Create"

3. **Copy Your Credentials:**
   - You'll see:
     - **Client ID**: (a number like 123456)
     - **Client Secret**: (a long string like abc123xyz...)
   - Keep this page open!

4. **Update the .env file:**
   ```bash
   # Open the .env file
   open -a TextEdit "/Users/narayan/Documents/IBM/AI Training Nov 2025/AI Projects/strava-dashboard/backend/.env"
   ```
   
   Replace these two lines:
   ```
   STRAVA_CLIENT_ID=your_strava_client_id_here
   STRAVA_CLIENT_SECRET=your_strava_client_secret_here
   ```
   
   With your actual values from Strava:
   ```
   STRAVA_CLIENT_ID=123456
   STRAVA_CLIENT_SECRET=abc123xyz...
   ```
   
   Save and close the file.

---

## 🚀 STEP 2: Start the Application

### Option A: Use the Startup Script (Easiest!)

Open Terminal and run:
```bash
cd "/Users/narayan/Documents/IBM/AI Training Nov 2025/AI Projects/strava-dashboard"
./start.sh
```

### Option B: Manual Start (Two Terminals)

**Terminal 1 - Backend:**
```bash
cd "/Users/narayan/Documents/IBM/AI Training Nov 2025/AI Projects/strava-dashboard/backend"
npm run dev
```

Wait until you see:
```
✅ Server running on port 5000
```

**Terminal 2 - Frontend:**
```bash
cd "/Users/narayan/Documents/IBM/AI Training Nov 2025/AI Projects/strava-dashboard/frontend"
npm run dev
```

Wait until you see:
```
➜  Local:   http://localhost:3000/
```

---

## 🎉 STEP 3: Use the App!

1. **Open your browser:** http://localhost:3000

2. **Click "Login with Strava"**
   - You'll be redirected to Strava
   - Click "Authorize"
   - You'll be redirected back to your dashboard

3. **Sync Your Activities:**
   - Click the "🔄 Sync Activities" button
   - Wait for your activities to import

4. **Explore:**
   - ✅ View your activities with maps
   - ✅ See your statistics
   - ✅ Search for friends
   - ✅ Compare performance
   - ✅ Check leaderboards

---

## 🛠️ Troubleshooting

### "Cannot find module" error
```bash
cd backend && npm install
cd ../frontend && npm install
```

### "Database connection failed"
PostgreSQL is already running, but if you see errors:
```bash
brew services restart postgresql
```

### "Port already in use"
Something is using port 5000 or 3000. Kill it:
```bash
lsof -ti:5000 | xargs kill -9
lsof -ti:3000 | xargs kill -9
```

### Strava login not working
- Make sure you added your Client ID and Secret to `.env`
- Check that Authorization Callback Domain is set to `localhost` in Strava settings

---

## 📝 Quick Commands

```bash
# Check if PostgreSQL is running
pg_isready

# View backend logs
cd backend && npm run dev

# View frontend logs  
cd frontend && npm run dev

# Stop everything
Press Ctrl+C in both terminal windows
```

---

## 🎯 What You Can Do

Once logged in:
1. **Dashboard** - View recent activities and stats
2. **Activity Details** - Click any activity to see full details and route map
3. **Compare** - Compare your performance with friends
4. **Leaderboard** - See rankings by distance, elevation, speed
5. **Friends** - Search and connect with other users

---

## 📍 Important URLs

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000
- **Health Check**: http://localhost:5000/health
- **Strava API Settings**: https://www.strava.com/settings/api

---

## 🆘 Need Help?

1. Check both terminal windows for error messages
2. Open browser console (F12) to see frontend errors
3. Make sure both backend and frontend are running
4. Verify your Strava credentials in `.env`

**Ready to start? Go to STEP 1 above! 🚀**