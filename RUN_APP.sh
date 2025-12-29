#!/bin/bash

echo "🚀 Starting Strava Dashboard Application"
echo "========================================"
echo ""

# Navigate to project directory
cd "/Users/narayan/Documents/IBM/AI Training Nov 2025/AI Projects/strava-dashboard"

# Kill any existing processes
echo "🧹 Cleaning up old processes..."
pkill -f "nodemon" 2>/dev/null
pkill -f "vite" 2>/dev/null
sleep 2

# Start backend
echo ""
echo "🔧 Starting Backend Server (port 5001)..."
cd backend
npm run dev > /tmp/strava-backend.log 2>&1 &
BACKEND_PID=$!
echo "   Backend PID: $BACKEND_PID"

# Wait for backend to start
echo "   Waiting for backend to initialize..."
sleep 5

# Check if backend started successfully
if curl -s http://localhost:5001/health > /dev/null 2>&1; then
    echo "   ✅ Backend is running on http://localhost:5001"
else
    echo "   ⚠️  Backend may still be starting... check logs at /tmp/strava-backend.log"
fi

# Start frontend
echo ""
echo "🎨 Starting Frontend Server (port 3000)..."
cd ../frontend
npm run dev > /tmp/strava-frontend.log 2>&1 &
FRONTEND_PID=$!
echo "   Frontend PID: $FRONTEND_PID"

# Wait for frontend to start
echo "   Waiting for frontend to initialize..."
sleep 5

echo ""
echo "✅ Application Started!"
echo "========================================"
echo ""
echo "📍 Access your app at:"
echo "   🌐 Frontend: http://localhost:3000"
echo "   🔧 Backend:  http://localhost:5001"
echo ""
echo "📋 Process IDs:"
echo "   Backend:  $BACKEND_PID"
echo "   Frontend: $FRONTEND_PID"
echo ""
echo "📝 Logs:"
echo "   Backend:  tail -f /tmp/strava-backend.log"
echo "   Frontend: tail -f /tmp/strava-frontend.log"
echo ""
echo "🛑 To stop the servers:"
echo "   kill $BACKEND_PID $FRONTEND_PID"
echo "   or press Ctrl+C and run: pkill -f nodemon && pkill -f vite"
echo ""
echo "🎉 Open http://localhost:3000 in your browser!"
echo ""

# Keep script running
echo "Press Ctrl+C to stop both servers..."
trap "echo ''; echo '🛑 Stopping servers...'; kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; echo 'Servers stopped.'; exit" INT

# Wait indefinitely
while true; do
    sleep 1
done

# Made with Bob
