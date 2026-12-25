#!/usr/bin/env python3
"""
Movie List Backend Server
Handles movie lists with Firebase integration
"""

import os
import uuid
from typing import Optional, List
from datetime import datetime
from fastapi import FastAPI, HTTPException, Depends, Header, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import firebase_admin
from firebase_admin import credentials, auth, firestore

# ── Config ──────────────────────────────────────────────────────────────

SERVICE_ACCOUNT_FILE = "serviceAccountKey.json"
firebase_initialized = False

if os.path.exists(SERVICE_ACCOUNT_FILE):
    try:
        cred = credentials.Certificate(SERVICE_ACCOUNT_FILE)
        firebase_admin.initialize_app(cred)
        firebase_initialized = True
        print("✅ Firebase initialized")
    except Exception as e:
        print(f"⚠️ Failed to initialize Firebase: {e}")

db = firestore.client() if firebase_initialized else None

app = FastAPI(title="Movie List Backend", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Root ────────────────────────────────────────────────────────────────

@app.get("/")
async def root():
    return {
        "message": "🎬 Movie List Backend",
        "version": "1.0.0",
        "firebase": firebase_initialized,
        "endpoints": {
            "movies": "/movies (GET/POST)",
            "movie": "/movies/{id} (PUT/DELETE)",
            "search": "/movies/search?query=... (GET)",
            "status": "/movies/{id}/status (PUT)",
            "health": "/health"
        }
    }

@app.get("/health")
async def health():
    return {
        "status": "ok",
        "firebase": firebase_initialized,
        "firestore": db is not None
    }

# ── Auth ──────────────────────────────────────────────────────────────────

async def get_current_user(authorization: Optional[str] = Header(None)):
    if not authorization:
        raise HTTPException(status_code=401, detail="Missing auth header")

    try:
        token = authorization.split(" ")[1] if " " in authorization else authorization
        decoded = auth.verify_id_token(token)
        return decoded
    except Exception as e:
        raise HTTPException(status_code=401, detail=f"Invalid token: {e}")

# ── Models ────────────────────────────────────────────────────────────────

class Movie(BaseModel):
    id: str
    title: str
    posterPath: Optional[str] = None
    backdropPath: Optional[str] = None
    overview: str = ""
    rating: float = 0.0
    releaseYear: int = 2024
    genres: List[str] = []
    cast: List[str] = []
    director: Optional[str] = None
    runtime: int = 0
    status: str = "watchlist"
    userRating: float = 0.0
    userReview: str = ""
    dateAdded: str
    dateWatched: Optional[str] = None
    userId: str = ""

# ── Mock Data ─────────────────────────────────────────────────────────────

MOCK_MOVIES = [
    {
        "id": "1",
        "title": "The Matrix",
        "releaseYear": 1999,
        "overview": "A computer programmer discovers reality is a simulation",
        "rating": 8.7,
        "posterPath": "/f89U3ADr1oiB1s9GkdPOEpXUk5H.jpg",
        "genres": ["Action", "Sci-Fi"],
        "director": "Lana Wachowski",
        "runtime": 136
    },
    {
        "id": "2",
        "title": "Inception",
        "releaseYear": 2010,
        "overview": "A thief who steals corporate secrets through dream-sharing technology",
        "rating": 8.8,
        "posterPath": "/9gk7adHYeDvHkCSEqAvQNLV5Uge.jpg",
        "genres": ["Action", "Sci-Fi", "Thriller"],
        "director": "Christopher Nolan",
        "runtime": 148
    },
    {
        "id": "3",
        "title": "The Shawshank Redemption",
        "releaseYear": 1994,
        "overview": "Two imprisoned men bond over a number of years",
        "rating": 9.3,
        "posterPath": "/q6y0Go1tsGEsmtFryDOJo3dEmqu.jpg",
        "genres": ["Drama"],
        "director": "Frank Darabont",
        "runtime": 142
    },
    {
        "id": "4",
        "title": "Pulp Fiction",
        "releaseYear": 1994,
        "overview": "The lives of two mob hitmen, a boxer, and a gangster's wife intertwine",
        "rating": 8.9,
        "posterPath": "/d5iIlFn5s0ImszYzBPb8JPIfbXD.jpg",
        "genres": ["Crime", "Drama"],
        "director": "Quentin Tarantino",
        "runtime": 154
    },
    {
        "id": "5",
        "title": "The Dark Knight",
        "releaseYear": 2008,
        "overview": "When the menace known as the Joker wreaks havoc and chaos on the people of Gotham",
        "rating": 9.0,
        "posterPath": "/qJ2tW6WMUDux911r6m7haRef0WH.jpg",
        "genres": ["Action", "Crime", "Drama"],
        "director": "Christopher Nolan",
        "runtime": 152
    }
]

# ── Routes ────────────────────────────────────────────────────────────────

@app.get("/movies/search")
async def search_movies(query: str, user: dict = Depends(get_current_user)):
    """Search for movies (mock data for demo)"""
    results = [m for m in MOCK_MOVIES if query.lower() in m['title'].lower()]
    return results

@app.get("/movies")
async def get_movies(
        status: Optional[str] = None,
        user: dict = Depends(get_current_user)
):
    """Get user's movie list"""
    if not db:
        raise HTTPException(status_code=503, detail="Firestore unavailable")

    try:
        collection = db.collection('users').document(user['uid']).collection('movies')
        if status:
            docs = collection.where('status', '==', status).stream()
        else:
            docs = collection.stream()
        return [doc.to_dict() for doc in docs]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/movies")
async def add_movie(movie: Movie, user: dict = Depends(get_current_user)):
    """Add movie to user's list"""
    if not db:
        raise HTTPException(status_code=503, detail="Firestore unavailable")

    movie.userId = user['uid']
    movie.dateAdded = datetime.now().isoformat()

    try:
        db.collection('users').document(user['uid']).collection('movies').document(movie.id).set(movie.dict())
        return movie
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.put("/movies/{movie_id}/status")
async def update_movie_status(
        movie_id: str,
        status: dict,
        user: dict = Depends(get_current_user)
):
    """Update movie status"""
    if not db:
        raise HTTPException(status_code=503, detail="Firestore unavailable")

    try:
        update_data = {
            'status': status['status'],
            'dateWatched': datetime.now().isoformat() if status['status'] == 'watched' else None
        }
        db.collection('users').document(user['uid']).collection('movies').document(movie_id).update(update_data)
        return {"updated": True}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.put("/movies/{movie_id}/rate")
async def rate_movie(
        movie_id: str,
        rating: dict,
        user: dict = Depends(get_current_user)
):
    """Rate a movie"""
    if not db:
        raise HTTPException(status_code=503, detail="Firestore unavailable")

    try:
        db.collection('users').document(user['uid']).collection('movies').document(movie_id).update({
            'userRating': rating['rating'],
            'userReview': rating.get('review', '')
        })
        return {"updated": True}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.delete("/movies/{movie_id}")
async def remove_movie(movie_id: str, user: dict = Depends(get_current_user)):
    """Remove movie from user's list"""
    if not db:
        raise HTTPException(status_code=503, detail="Firestore unavailable")

    try:
        db.collection('users').document(user['uid']).collection('movies').document(movie_id).delete()
        return {"deleted": True}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ── Entry point ──────────────────────────────────────────────────────────

if __name__ == "__main__":
    import uvicorn
    import socket

    local_ip = socket.gethostbyname(socket.gethostname())

    print(f"\n{'='*50}")
    print(f"  🎬 Movie List Backend")
    print(f"{'='*50}")
    print(f"  Local:   http://localhost:8001")
    print(f"  Network: http://{local_ip}:8001")
    print(f"  Firebase: {'✅ Connected' if firebase_initialized else '❌ Not connected'}")
    print(f"{'='*50}\n")

    uvicorn.run(app, host="0.0.0.0", port=8001)