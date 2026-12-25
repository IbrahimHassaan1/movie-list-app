import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../models/movie_models.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AddMovieScreen extends StatefulWidget {
  @override
  _AddMovieScreenState createState() => _AddMovieScreenState();
}

class _AddMovieScreenState extends State<AddMovieScreen> {
  final _searchController = TextEditingController();
  String _selectedStatus = 'watchlist';
  List<Movie> _searchResults = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchMovies() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final provider = context.read<MovieProvider>();
      await provider.searchMovies(query);
      setState(() {
        _searchResults = provider.searchResults;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Search failed: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Movie'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search for a movie...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (_) => _searchMovies(),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _searchMovies,
                  child: _isLoading
                      ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : Icon(Icons.search),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    minimumSize: Size(50, 56),
                  ),
                ),
              ],
            ),
          ),

          // Status filter
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('Add to:'),
                SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField(
                    value: _selectedStatus,
                    items: ['watchlist', 'watching', 'watched', 'dropped'].map((s) {
                      return DropdownMenuItem(
                        value: s,
                        child: Text(s.toUpperCase()),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedStatus = v as String),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16),

          // Results
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Search for a movie',
                    style: TextStyle(color: Colors.grey),
                  ),
                  Text(
                    'Enter a movie title to find it',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final movie = _searchResults[index];
                return _buildSearchResult(movie);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResult(Movie movie) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      color: Colors.grey.shade900,
      child: ListTile(
        leading: movie.posterPath != null
            ? CachedNetworkImage(
          imageUrl: 'https://image.tmdb.org/t/p/w92${movie.posterPath}',
          width: 50,
          height: 75,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            width: 50,
            height: 75,
            color: Colors.grey.shade800,
          ),
        )
            : Container(
          width: 50,
          height: 75,
          color: Colors.grey.shade800,
          child: Icon(Icons.movie),
        ),
        title: Text(movie.title),
        subtitle: Text(
          '${movie.releaseYear} • ${movie.rating.toStringAsFixed(1)}⭐',
        ),
        trailing: ElevatedButton(
          onPressed: () {
            _addMovie(movie);
          },
          child: Text('Add'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }

  void _addMovie(Movie movie) async {
    final provider = context.read<MovieProvider>();
    final addedMovie = movie.copyWith(
      status: _selectedStatus,
    );

    await provider.addMovie(addedMovie);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added "${movie.title}" to $_selectedStatus'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context, true);
  }
}