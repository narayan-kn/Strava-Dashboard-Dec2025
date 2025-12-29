import React, { useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';

const Login = () => {
  const { login, authenticated } = useAuth();
  const navigate = useNavigate();

  useEffect(() => {
    if (authenticated) {
      navigate('/dashboard');
    }
  }, [authenticated, navigate]);

  return (
    <div className="min-h-screen bg-gradient-to-br from-strava to-strava-dark flex items-center justify-center p-4">
      <div className="bg-white rounded-lg shadow-2xl p-8 max-w-md w-full">
        <div className="text-center mb-8">
          <h1 className="text-4xl font-bold text-gray-800 mb-2">🏃 Strava Dashboard</h1>
          <p className="text-gray-600">Track, Compare, and Compete</p>
        </div>

        <div className="space-y-4 mb-8">
          <div className="flex items-center space-x-2">
            <span className="text-green-500">✓</span>
            <span className="text-gray-700">View your activities and stats</span>
          </div>
          <div className="flex items-center space-x-2">
            <span className="text-green-500">✓</span>
            <span className="text-gray-700">See activity routes on interactive maps</span>
          </div>
          <div className="flex items-center space-x-2">
            <span className="text-green-500">✓</span>
            <span className="text-gray-700">Compare performance with friends</span>
          </div>
          <div className="flex items-center space-x-2">
            <span className="text-green-500">✓</span>
            <span className="text-gray-700">Compete on leaderboards</span>
          </div>
        </div>

        <button
          onClick={login}
          className="w-full bg-strava hover:bg-strava-dark text-white font-bold py-3 px-4 rounded-lg transition duration-200 transform hover:scale-105"
        >
          🔗 Login with Strava
        </button>
      </div>
    </div>
  );
};

export default Login;
