# Strava Dashboard - UI Wireframes & Mockups

## Overview
This document provides visual descriptions and ASCII wireframes of the application's user interface.

---

## 1. Login Page

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│                    🏃 STRAVA DASHBOARD                      │
│                                                             │
│              Track, Compare, and Compete                    │
│                                                             │
│                                                             │
│              ┌─────────────────────────────┐               │
│              │                             │               │
│              │   🔗 Login with Strava     │               │
│              │                             │               │
│              └─────────────────────────────┘               │
│                                                             │
│                                                             │
│         Features:                                           │
│         ✓ View your activities and stats                   │
│         ✓ See activity routes on interactive maps          │
│         ✓ Compare performance with friends                 │
│         ✓ Compete on leaderboards                          │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 2. Main Dashboard

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ 🏃 Strava Dashboard    [Search Users 🔍]    [Profile ▼]  [Logout]          │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─ Navigation ────────────────────────────────────────────────────────┐   │
│  │  Dashboard | Activities | Maps | Compare | Leaderboard | Friends   │   │
│  └────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Quick Stats (This Week) ──────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  📊 Distance      ⏱️ Time        🏔️ Elevation    🏃 Activities     │   │
│  │     42.5 km        5h 23m          1,234 m          8              │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Recent Activities ─────────────────┐  ┌─ Activity Map ──────────┐    │
│  │                                      │  │                          │    │
│  │  🏃 Morning Run                     │  │    [Interactive Map]     │    │
│  │  📍 New York, NY                    │  │                          │    │
│  │  📊 5.2 km | ⏱️ 28:45 | ⚡ 5:32/km │  │    Shows recent          │    │
│  │  🏔️ 45m | ❤️ 145 bpm              │  │    activity routes       │    │
│  │  ────────────────────────────────   │  │    with markers          │    │
│  │                                      │  │                          │    │
│  │  🚴 Evening Ride                    │  │    [Zoom controls]       │    │
│  │  📍 Brooklyn, NY                    │  │    [Layer options]       │    │
│  │  📊 15.8 km | ⏱️ 42:15 | ⚡ 22.4km/h│  │                          │    │
│  │  🏔️ 120m | ❤️ 132 bpm             │  │                          │    │
│  │  ────────────────────────────────   │  │                          │    │
│  │                                      │  │                          │    │
│  │  [Load More Activities]             │  │                          │    │
│  │                                      │  │                          │    │
│  └──────────────────────────────────────┘  └──────────────────────────┘    │
│                                                                             │
│  ┌─ Performance Charts ────────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  Weekly Distance Trend                Monthly Comparison            │   │
│  │  ┌────────────────────┐              ┌────────────────────┐        │   │
│  │  │     📈 Chart       │              │     📊 Chart       │        │   │
│  │  │  Line graph showing│              │  Bar chart showing │        │   │
│  │  │  distance over time│              │  monthly totals    │        │   │
│  │  └────────────────────┘              └────────────────────┘        │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Activity Detail View

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ 🏃 Strava Dashboard                                    [Back to Dashboard]  │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─ Activity Details ──────────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  🏃 Morning Run in Central Park                                     │   │
│  │  📅 December 15, 2025 at 7:30 AM                                    │   │
│  │  📍 Started: Central Park, New York, NY                             │   │
│  │                                                                      │   │
│  │  ┌─ Metrics ────────────────────────────────────────────────────┐  │   │
│  │  │                                                               │  │   │
│  │  │  📊 Distance: 5.2 km          ⏱️ Moving Time: 28:45         │  │   │
│  │  │  ⚡ Avg Pace: 5:32/km         🏃 Avg Speed: 10.8 km/h        │  │   │
│  │  │  🏔️ Elevation Gain: 45 m     ❤️ Avg HR: 145 bpm            │  │   │
│  │  │  💪 Max HR: 168 bpm           🔥 Calories: 312 kcal         │  │   │
│  │  │  👍 Kudos: 12                 💬 Comments: 3                 │  │   │
│  │  │                                                               │  │   │
│  │  └───────────────────────────────────────────────────────────────┘  │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Route Map ─────────────────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │              [Full-Screen Interactive Map]                          │   │
│  │                                                                      │   │
│  │    🟢 Start Point                                                   │   │
│  │    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━  │   │
│  │                     Route polyline showing path                     │   │
│  │    ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━  │   │
│  │                                                            🔴 End    │   │
│  │                                                                      │   │
│  │    [Zoom In] [Zoom Out] [Fit to Route] [Satellite View]           │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Elevation Profile ─────────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  Elevation (m)                                                       │   │
│  │  100 ┤     ╱╲                                                       │   │
│  │   80 ┤    ╱  ╲    ╱╲                                               │   │
│  │   60 ┤   ╱    ╲  ╱  ╲                                              │   │
│  │   40 ┤  ╱      ╲╱    ╲                                             │   │
│  │   20 ┤ ╱              ╲                                            │   │
│  │    0 └─────────────────────────────────────────────────────────    │   │
│  │      0km    1km    2km    3km    4km    5km                         │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 4. Comparison View

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ 🏃 Strava Dashboard - Compare Athletes                                     │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─ Select Users to Compare ──────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  [You ✓]  [John Doe ✓]  [Jane Smith ✓]  [+ Add User]              │   │
│  │                                                                      │   │
│  │  Time Period: [This Week ▼]  [This Month]  [This Year]  [Custom]  │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Side-by-Side Comparison ──────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  Metric          │  You        │  John Doe   │  Jane Smith         │   │
│  │  ────────────────┼─────────────┼─────────────┼─────────────────    │   │
│  │  📊 Distance     │  42.5 km 🥇 │  38.2 km    │  45.1 km 🥇        │   │
│  │  ⏱️ Time         │  5h 23m     │  4h 52m 🥇  │  5h 45m            │   │
│  │  🏔️ Elevation   │  1,234 m    │  980 m      │  1,456 m 🥇        │   │
│  │  🏃 Activities   │  8          │  6          │  10 🥇             │   │
│  │  ⚡ Avg Pace     │  5:32/km 🥇 │  5:45/km    │  5:28/km 🥇        │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Visual Comparison Charts ─────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  Distance Comparison (km)          Activity Type Distribution       │   │
│  │  ┌────────────────────┐            ┌────────────────────┐          │   │
│  │  │  📊 Bar Chart      │            │  🥧 Pie Charts     │          │   │
│  │  │  Comparing total   │            │  Showing activity  │          │   │
│  │  │  distance for each │            │  type breakdown    │          │   │
│  │  │  user              │            │  for each user     │          │   │
│  │  └────────────────────┘            └────────────────────┘          │   │
│  │                                                                      │   │
│  │  Weekly Trend Comparison                                            │   │
│  │  ┌──────────────────────────────────────────────────────┐          │   │
│  │  │  📈 Line Chart with multiple lines                   │          │   │
│  │  │  Each user represented by different color            │          │   │
│  │  │  Showing distance over time                          │          │   │
│  │  └──────────────────────────────────────────────────────┘          │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Map Overlay ───────────────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │              [Interactive Map with Multiple Routes]                 │   │
│  │                                                                      │   │
│  │    Your routes: ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━  │   │
│  │    John's routes: ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━ ━  │   │
│  │    Jane's routes: ┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄  │   │
│  │                                                                      │   │
│  │    [Toggle Layers] [Filter by Activity Type]                       │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 5. Leaderboard View

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ 🏃 Strava Dashboard - Leaderboard                                          │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─ Filters ───────────────────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  Period: [This Week ▼]  Category: [Distance ▼]  Type: [All ▼]     │   │
│  │  Scope: [○ All Users  ● My Connections Only]                       │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Top Performers (This Week - Distance) ────────────────────────────┐   │
│  │                                                                      │   │
│  │  Rank │ Athlete          │ Distance  │ Activities │ Avg Pace       │   │
│  │  ─────┼──────────────────┼───────────┼────────────┼────────────    │   │
│  │  🥇 1  │ Jane Smith       │ 85.2 km   │ 12         │ 5:15/km       │   │
│  │  🥈 2  │ Mike Johnson     │ 72.8 km   │ 10         │ 5:28/km       │   │
│  │  🥉 3  │ Sarah Williams   │ 68.5 km   │ 9          │ 5:32/km       │   │
│  │     4  │ You              │ 42.5 km   │ 8          │ 5:32/km  ⭐   │   │
│  │     5  │ John Doe         │ 38.2 km   │ 6          │ 5:45/km       │   │
│  │     6  │ Emily Brown      │ 35.7 km   │ 7          │ 5:52/km       │   │
│  │     7  │ David Lee        │ 32.1 km   │ 5          │ 6:05/km       │   │
│  │     8  │ Lisa Anderson    │ 28.9 km   │ 6          │ 6:15/km       │   │
│  │     9  │ Tom Wilson       │ 25.4 km   │ 4          │ 6:22/km       │   │
│  │    10  │ Amy Martinez     │ 22.8 km   │ 5          │ 6:30/km       │   │
│  │                                                                      │   │
│  │  [View Full Leaderboard]                                            │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Category Leaderboards ─────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  🏔️ Most Elevation        ⚡ Fastest Pace        🏃 Most Activities │   │
│  │  ┌──────────────────┐     ┌──────────────────┐   ┌────────────────┐│   │
│  │  │ 1. Sarah W.      │     │ 1. Mike J.       │   │ 1. Jane S.     ││   │
│  │  │    2,456 m       │     │    4:45/km       │   │    12 runs     ││   │
│  │  │                  │     │                  │   │                ││   │
│  │  │ 2. Jane S.       │     │ 2. Jane S.       │   │ 2. Mike J.     ││   │
│  │  │    1,892 m       │     │    5:15/km       │   │    10 runs     ││   │
│  │  │                  │     │                  │   │                ││   │
│  │  │ 3. You           │     │ 3. Sarah W.      │   │ 3. Sarah W.    ││   │
│  │  │    1,234 m  ⭐   │     │    5:28/km       │   │    9 runs      ││   │
│  │  └──────────────────┘     └──────────────────┘   └────────────────┘│   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Your Progress ─────────────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  📈 You're ranked #4 this week!                                     │   │
│  │  💪 You're 27.6 km away from 3rd place                              │   │
│  │  🎯 Keep it up! You've improved 2 positions from last week          │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 6. Friends/Connections View

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ 🏃 Strava Dashboard - Friends                                              │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌─ Search Users ──────────────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  [Search by name... 🔍]                              [Search]       │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ Pending Requests (2) ──────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  👤 Mike Johnson wants to connect                                   │   │
│  │     [Accept] [Decline]                                              │   │
│  │                                                                      │   │
│  │  👤 Sarah Williams wants to connect                                 │   │
│  │     [Accept] [Decline]                                              │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
│  ┌─ My Connections (8) ────────────────────────────────────────────────┐   │
│  │                                                                      │   │
│  │  ┌─────────────────────────────────────────────────────────────┐   │   │
│  │  │ 👤 Jane Smith                                    [Compare]  │   │   │
│  │  │    📊 85.2 km this week | 🏃 12 activities                  │   │   │
│  │  │    Last activity: Morning Run - 2 hours ago                 │   │   │
│  │  │    [View Profile] [Message] [Remove]                        │   │   │
│  │  └─────────────────────────────────────────────────────────────┘   │   │
│  │                                                                      │   │
│  │  ┌─────────────────────────────────────────────────────────────┐   │   │
│  │  │ 👤 John Doe                                      [Compare]  │   │   │
│  │  │    📊 38.2 km this week | 🏃 6 activities                   │   │   │
│  │  │    Last activity: Evening Ride - 5 hours ago                │   │   │
│  │  │    [View Profile] [Message] [Remove]                        │   │   │
│  │  └─────────────────────────────────────────────────────────────┘   │   │
│  │                                                                      │   │
│  │  ┌─────────────────────────────────────────────────────────────┐   │   │
│  │  │ 👤 Emily Brown                                   [Compare]  │   │   │
│  │  │    📊 35.7 km this week | 🏃 7 activities                   │   │   │
│  │  │    Last activity: Lunch Run - 1 day ago                     │   │   │
│  │  │    [View Profile] [Message] [Remove]                        │   │   │
│  │  └─────────────────────────────────────────────────────────────┘   │   │
│  │                                                                      │   │
│  │  [Load More]                                                         │   │
│  │                                                                      │   │
│  └──────────────────────────────────────────────────────────────────────┘   │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 7. Mobile Responsive View

```
┌─────────────────────┐
│ 🏃 Strava Dashboard │
│ ☰                   │
├─────────────────────┤
│                     │
│ Quick Stats         │
│ ┌─────────────────┐ │
│ │ 📊 42.5 km      │ │
│ │ ⏱️ 5h 23m       │ │
│ │ 🏔️ 1,234 m     │ │
│ │ 🏃 8 activities │ │
│ └─────────────────┘ │
│                     │
│ Recent Activities   │
│ ┌─────────────────┐ │
│ │ 🏃 Morning Run  │ │
│ │ 5.2 km | 28:45  │ │
│ │ [View Map]      │ │
│ └─────────────────┘ │
│                     │
│ ┌─────────────────┐ │
│ │ 🚴 Evening Ride │ │
│ │ 15.8 km | 42:15 │ │
│ │ [View Map]      │ │
│ └─────────────────┘ │
│                     │
│ [Load More]         │
│                     │
│ ┌─────────────────┐ │
│ │ [Compare]       │ │
│ │ [Leaderboard]   │ │
│ │ [Friends]       │ │
│ └─────────────────┘ │
│                     │
└─────────────────────┘
```

---

## Color Scheme

### Primary Colors
- **Primary Blue**: #FC4C02 (Strava Orange)
- **Secondary Blue**: #2C3E50 (Dark Blue-Gray)
- **Success Green**: #27AE60
- **Warning Yellow**: #F39C12
- **Danger Red**: #E74C3C

### Activity Type Colors
- **Run**: #FC4C02 (Orange)
- **Ride**: #3498DB (Blue)
- **Swim**: #1ABC9C (Teal)
- **Walk**: #95A5A6 (Gray)
- **Hike**: #16A085 (Dark Teal)

### Chart Colors
- **User 1**: #FC4C02
- **User 2**: #3498DB
- **User 3**: #9B59B6
- **User 4**: #E74C3C

---

## Key UI Features

### 1. **Responsive Design**
- Desktop: Full multi-column layout
- Tablet: 2-column layout
- Mobile: Single column, stacked components

### 2. **Interactive Elements**
- Hover effects on cards and buttons
- Smooth transitions and animations
- Loading skeletons for data fetching
- Toast notifications for actions

### 3. **Map Features**
- Zoom controls
- Layer switching (street/satellite)
- Route polylines with activity colors
- Start/end markers
- Popup info windows
- Fullscreen mode

### 4. **Charts**
- Interactive tooltips
- Legend with toggle
- Responsive sizing
- Multiple chart types (line, bar, pie)
- Comparison overlays

### 5. **Accessibility**
- Keyboard navigation
- Screen reader support
- High contrast mode
- Focus indicators
- ARIA labels

---

## User Flow

```
Login → Dashboard → View Activities → Activity Detail → View Map
                  ↓
                  Compare → Select Users → View Comparison → Charts & Maps
                  ↓
                  Leaderboard → View Rankings → Filter Categories
                  ↓
                  Friends → Search Users → Send Request → Accept/Decline
```

---

## Technical Implementation Notes

### Frontend Components
- React functional components with hooks
- Context API for global state (auth, user)
- React Router for navigation
- Leaflet for maps
- Recharts for data visualization
- Tailwind CSS for styling

### Backend API Structure
- RESTful API endpoints
- JWT authentication
- PostgreSQL database
- Express middleware for validation
- Error handling with proper status codes

### Real-time Features (Future)
- WebSocket for live activity updates
- Push notifications for friend requests
- Real-time leaderboard updates

---

This wireframe document provides a comprehensive visual guide for the Strava Dashboard application. The actual implementation will include smooth animations, responsive interactions, and a polished user experience.