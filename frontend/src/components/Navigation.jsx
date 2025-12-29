import React from 'react';
import { Link, useLocation } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';

const Navigation = () => {
  const { user, logout } = useAuth();
  const location = useLocation();

  const isActive = (path) => location.pathname === path;

  return (
    <nav className="bg-white shadow-md">
      <div className="container mx-auto px-4">
        <div className="flex items-center justify-between h-16">
          <div className="flex items-center space-x-8">
            <Link to="/dashboard" className="text-2xl font-bold text-strava">
              🏃 Strava Dashboard
            </Link>
            
            <div className="hidden md:flex space-x-4">
              <Link
                to="/dashboard"
                className={`px-3 py-2 rounded-md ${
                  isActive('/dashboard')
                    ? 'bg-strava text-white'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                Dashboard
              </Link>
              <Link
                to="/compare"
                className={`px-3 py-2 rounded-md ${
                  isActive('/compare')
                    ? 'bg-strava text-white'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                Compare
              </Link>
              <Link
                to="/leaderboard"
                className={`px-3 py-2 rounded-md ${
                  isActive('/leaderboard')
                    ? 'bg-strava text-white'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                Leaderboard
              </Link>
              <Link
                to="/friends"
                className={`px-3 py-2 rounded-md ${
                  isActive('/friends')
                    ? 'bg-strava text-white'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                Friends
              </Link>
            </div>
          </div>

          <div className="flex items-center space-x-4">
            {user && (
              <div className="flex items-center space-x-2">
                {user.profile_picture && (
                  <img
                    src={user.profile_picture}
                    alt={user.username}
                    className="w-8 h-8 rounded-full"
                  />
                )}
                <span className="text-gray-700">{user.first_name || user.username}</span>
              </div>
            )}
            <button
              onClick={logout}
              className="px-4 py-2 bg-gray-200 hover:bg-gray-300 rounded-md text-gray-700"
            >
              Logout
            </button>
          </div>
        </div>
      </div>
    </nav>
  );
};

export default Navigation;
