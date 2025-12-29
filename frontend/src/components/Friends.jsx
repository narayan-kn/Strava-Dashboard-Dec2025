import React, { useState, useEffect } from 'react';
import Navigation from './Navigation';
import { userAPI } from '../services/api';

const Friends = () => {
  const [connections, setConnections] = useState([]);
  const [pendingRequests, setPendingRequests] = useState([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [searchResults, setSearchResults] = useState([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    loadData();
  }, []);

  const loadData = async () => {
    try {
      const [connectionsRes, pendingRes] = await Promise.all([
        userAPI.getConnections(),
        userAPI.getPendingRequests(),
      ]);
      setConnections(connectionsRes.data);
      setPendingRequests(pendingRes.data);
    } catch (error) {
      console.error('Failed to load data:', error);
    }
  };

  const handleSearch = async () => {
    if (!searchQuery.trim()) return;

    try {
      setLoading(true);
      const response = await userAPI.search(searchQuery);
      setSearchResults(response.data);
    } catch (error) {
      console.error('Search failed:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleSendRequest = async (userId) => {
    try {
      await userAPI.sendConnectionRequest(userId);
      alert('Connection request sent!');
      setSearchResults([]);
      setSearchQuery('');
    } catch (error) {
      console.error('Failed to send request:', error);
      alert('Failed to send connection request');
    }
  };

  const handleAcceptRequest = async (requestId) => {
    try {
      await userAPI.acceptConnection(requestId);
      await loadData();
    } catch (error) {
      console.error('Failed to accept request:', error);
    }
  };

  const handleRemoveConnection = async (connectionId) => {
    if (!confirm('Are you sure you want to remove this connection?')) return;

    try {
      await userAPI.removeConnection(connectionId);
      await loadData();
    } catch (error) {
      console.error('Failed to remove connection:', error);
    }
  };

  return (
    <div className="min-h-screen bg-gray-50">
      <Navigation />
      
      <div className="container mx-auto px-4 py-8">
        <h1 className="text-3xl font-bold text-gray-800 mb-6">Friends</h1>

        {/* Search Users */}
        <div className="bg-white rounded-lg shadow p-6 mb-6">
          <h2 className="text-xl font-bold text-gray-800 mb-4">Search Users</h2>
          <div className="flex gap-2">
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              onKeyPress={(e) => e.key === 'Enter' && handleSearch()}
              placeholder="Search by name..."
              className="flex-1 px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-strava"
            />
            <button
              onClick={handleSearch}
              disabled={loading}
              className="px-6 py-2 bg-strava hover:bg-strava-dark text-white rounded-lg disabled:opacity-50"
            >
              🔍 Search
            </button>
          </div>

          {searchResults.length > 0 && (
            <div className="mt-4 space-y-2">
              {searchResults.map((user) => (
                <div key={user.id} className="flex items-center justify-between p-3 border rounded-lg">
                  <div className="flex items-center space-x-3">
                    {user.profile_picture && (
                      <img src={user.profile_picture} alt={user.username} className="w-10 h-10 rounded-full" />
                    )}
                    <div>
                      <div className="font-semibold">{user.first_name} {user.last_name}</div>
                      <div className="text-sm text-gray-500">@{user.username}</div>
                    </div>
                  </div>
                  <button
                    onClick={() => handleSendRequest(user.id)}
                    className="px-4 py-2 bg-strava hover:bg-strava-dark text-white rounded-lg text-sm"
                  >
                    Connect
                  </button>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Pending Requests */}
        {pendingRequests.length > 0 && (
          <div className="bg-white rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-bold text-gray-800 mb-4">Pending Requests ({pendingRequests.length})</h2>
            <div className="space-y-3">
              {pendingRequests.map((request) => (
                <div key={request.id} className="flex items-center justify-between p-4 border rounded-lg">
                  <div className="flex items-center space-x-3">
                    {request.profile_picture && (
                      <img src={request.profile_picture} alt={request.username} className="w-12 h-12 rounded-full" />
                    )}
                    <div>
                      <div className="font-semibold">{request.first_name} {request.last_name}</div>
                      <div className="text-sm text-gray-500">@{request.username}</div>
                    </div>
                  </div>
                  <div className="flex gap-2">
                    <button
                      onClick={() => handleAcceptRequest(request.id)}
                      className="px-4 py-2 bg-green-500 hover:bg-green-600 text-white rounded-lg"
                    >
                      Accept
                    </button>
                    <button
                      onClick={() => handleRemoveConnection(request.id)}
                      className="px-4 py-2 bg-red-500 hover:bg-red-600 text-white rounded-lg"
                    >
                      Decline
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* My Connections */}
        <div className="bg-white rounded-lg shadow p-6">
          <h2 className="text-xl font-bold text-gray-800 mb-4">My Connections ({connections.length})</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {connections.map((conn) => (
              <div key={conn.id} className="p-4 border rounded-lg hover:shadow-md transition">
                <div className="flex items-center justify-between">
                  <div className="flex items-center space-x-3">
                    {conn.profile_picture && (
                      <img src={conn.profile_picture} alt={conn.username} className="w-12 h-12 rounded-full" />
                    )}
                    <div>
                      <div className="font-semibold">{conn.first_name} {conn.last_name}</div>
                      <div className="text-sm text-gray-500">@{conn.username}</div>
                    </div>
                  </div>
                  <button
                    onClick={() => handleRemoveConnection(conn.id)}
                    className="px-3 py-1 text-sm bg-gray-200 hover:bg-gray-300 rounded-lg"
                  >
                    Remove
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Friends;
