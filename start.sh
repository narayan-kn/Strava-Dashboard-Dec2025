#!/bin/bash

echo "🚀 Starting Strava Dashboard..."
echo ""
echo "📋 Checking prerequisites..."

# Check if .env has Strava credentials
if grep -q "your_strava_client_id_here" backend/.env; then
    echo "⚠️  WARNING: You need to add your Strava API credentials!"
    echo ""
    echo "1. Go to: https://www.strava.com/settings/api"
    echo "2. Create an app and get your Client ID and Secret"
    echo "3. Edit backend/.env and replace:"
    echo "   STRAVA_CLIENT_ID=your_strava_client_id_here"
    echo "   STRAVA_CLIENT_SECRET=your_strava_client_secret_here"
    echo ""
    echo "Then run this script again."
    exit 1
fi

echo "✅ Configuration looks good!"
echo ""
echo "🔧 Starting Backend (port 5000)..."
cd backend
npm run dev &
BACKEND_PID=$!

echo "⏳ Waiting for backend to start..."
sleep 3

echo ""
echo "🎨 Starting Frontend (port 3000)..."
cd ../frontend
npm run dev &
FRONTEND_PID=$!

echo ""
echo "✅ Both servers are starting!"
echo ""
echo "📍 URLs:"
echo "   Frontend: http://localhost:3000"
echo "   Backend:  http://localhost:5000"
echo ""
echo "Press Ctrl+C to stop both servers"
echo ""

# Wait for Ctrl+C
trap "echo ''; echo '🛑 Stopping servers...'; kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; exit" INT
wait
