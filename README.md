# Strava Dashboard - Multi-User Fitness Tracking Application

A comprehensive web application that connects to Strava accounts and displays various metrics including recent activities, statistics, trends, personal records, and interactive maps showing activity locations and routes. The application supports multiple users and provides comparison capabilities.

## Features

- 🏃 **Activity Tracking**: View all your Strava activities with detailed metrics
- 🗺️ **Interactive Maps**: See your routes on beautiful interactive maps using Leaflet
- 📊 **Statistics Dashboard**: Track your progress with comprehensive stats
- 👥 **Multi-User Support**: Connect with friends and compare performance
- 🏆 **Leaderboards**: Compete with others on various metrics
- 🔄 **Real-time Sync**: Sync your latest activities from Strava
- 📱 **Responsive Design**: Works perfectly on desktop, tablet, and mobile

## Technology Stack

### Backend
- Node.js & Express.js
- PostgreSQL database
- Strava OAuth authentication
- RESTful API architecture

### Frontend
- React 18 with Hooks
- React Router for navigation
- Leaflet for interactive maps
- Recharts for data visualization
- Tailwind CSS for styling
- Axios for API calls

## Prerequisites

- Node.js v18 or higher
- PostgreSQL database
- Strava API credentials (Client ID & Secret)
- npm or yarn

## Installation

### 1. Clone the repository
```bash
git clone <repository-url>
cd strava-dashboard
```

### 2. Set up the database
```bash
# Create PostgreSQL database
createdb strava_dashboard
```

### 3. Configure Backend
```bash
cd backend
cp .env.example .env
# Edit .env with your configuration
npm install
```

### 4. Configure Frontend
```bash
cd frontend
npm install
```

### 5. Get Strava API Credentials
1. Go to https://www.strava.com/settings/api
2. Create a new application
3. Copy Client ID and Client Secret
4. Set Authorization Callback Domain to: `localhost:5000`

### 6. Update Environment Variables

Backend `.env`:
```
PORT=5000
DATABASE_URL=postgresql://username:password@localhost:5432/strava_dashboard
STRAVA_CLIENT_ID=your_client_id
STRAVA_CLIENT_SECRET=your_client_secret
STRAVA_REDIRECT_URI=http://localhost:5000/api/auth/callback
SESSION_SECRET=your_random_secret
JWT_SECRET=your_jwt_secret
FRONTEND_URL=http://localhost:3000
NODE_ENV=development
```

## Running the Application

### Development Mode

Terminal 1 - Backend:
```bash
cd backend
npm run dev
```

Terminal 2 - Frontend:
```bash
cd frontend
npm run dev
```

The application will be available at:
- Frontend: http://localhost:3000
- Backend API: http://localhost:5000

## API Endpoints

### Authentication
- `GET /api/auth/strava` - Get Strava OAuth URL
- `GET /api/auth/callback` - Handle OAuth callback
- `GET /api/auth/status` - Check authentication status
- `POST /api/auth/logout` - Logout user
- `GET /api/auth/me` - Get current user

### Strava Data
- `GET /api/strava/athlete` - Get athlete profile
- `GET /api/strava/activities` - Get activities (paginated)
- `GET /api/strava/activity/:id` - Get activity details
- `GET /api/strava/stats` - Get athlete statistics
- `POST /api/strava/sync` - Sync activities from Strava

### Users
- `GET /api/users/search` - Search users
- `GET /api/users/:id` - Get user profile
- `GET /api/users/:id/activities` - Get user activities
- `GET /api/users/:id/stats` - Get user statistics
- `GET /api/users/connections` - Get connections
- `POST /api/users/connections/request` - Send connection request
- `PUT /api/users/connections/:id/accept` - Accept connection
- `DELETE /api/users/connections/:id` - Remove connection

### Comparison
- `POST /api/compare/users` - Compare multiple users
- `GET /api/compare/leaderboard` - Get leaderboard

## Project Structure

```
strava-dashboard/
├── backend/
│   ├── src/
│   │   ├── config/          # Database & Strava config
│   │   ├── controllers/     # Request handlers
│   │   ├── middleware/      # Auth & validation
│   │   ├── models/          # Database models
│   │   ├── routes/          # API routes
│   │   ├── services/        # Business logic
│   │   ├── utils/           # Helper functions
│   │   └── server.js        # Express app
│   └── package.json
├── frontend/
│   ├── src/
│   │   ├── components/      # React components
│   │   ├── contexts/        # React contexts
│   │   ├── services/        # API client
│   │   ├── utils/           # Helper functions
│   │   ├── App.jsx          # Main app component
│   │   └── main.jsx         # Entry point
│   └── package.json
└── README.md
```

## Usage

1. **Login**: Click "Login with Strava" and authorize the application
2. **Sync Activities**: Click the sync button to import your Strava activities
3. **View Dashboard**: See your recent activities, stats, and maps
4. **Connect with Friends**: Search for other users and send connection requests
5. **Compare Performance**: Select friends to compare your stats
6. **Check Leaderboards**: See how you rank against others

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Support

For issues and questions, please open an issue on GitHub.
