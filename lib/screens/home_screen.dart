import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/movie_provider.dart';
import '../models/movie_models.dart';
import 'add_movie_screen.dart';
import 'movie_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MovieProvider>().loadMovies();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovieProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('🎬 Movie List'),
        backgroundColor: Colors.deepPurple,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(text: 'All'),
            Tab(text: 'Watchlist'),
            Tab(text: 'Watching'),
            Tab(text: 'Watched'),
          ],
          onTap: (index) {
            final filters = ['all', 'watchlist', 'watching', 'watched'];
            provider.filterMovies(filters[index]);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => provider.loadMovies(),
          ),
          Consumer<MovieProvider>(
            builder: (context, provider, child) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Text(
                    provider.isAnonymous ? '👤 Guest' : '👤 ${provider.email?.split('@').first ?? 'User'}',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await provider.signOut();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Signed out')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search movies...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (query) {
                      if (query.isNotEmpty) {
                        provider.searchMovies(query);
                        _showSearchResults(provider);
                      }
                    },
                  ),
                ),
                SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    provider.loadMovies();
                  },
                ),
              ],
            ),
          ),

          // Stats
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('Total', provider.movies.length, Colors.purple),
                _buildStatCard(
                  'Watchlist',
                  provider.movies.where((m) => m.status == 'watchlist').length,
                  Colors.blue,
                ),
                _buildStatCard(
                  'Watching',
                  provider.movies.where((m) => m.status == 'watching').length,
                  Colors.orange,
                ),
                _buildStatCard(
                  'Watched',
                  provider.movies.where((m) => m.status == 'watched').length,
                  Colors.green,
                ),
              ],
            ),
          ),

          // Movies grid
          Expanded(
            child: provider.isLoading && provider.movies.isEmpty
                ? Center(child: CircularProgressIndicator())
                : provider.movies.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.movie, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No movies found',
                    style: TextStyle(color: Colors.grey),
                  ),
                  Text(
                    'Search and add movies to your list',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
                : GridView.builder(
              padding: EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: provider.movies.length,
              itemBuilder: (context, index) {
                final movie = provider.movies[index];
                return _buildMovieCard(movie);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddMovieScreen()),
          );
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildMovieCard(Movie movie) {
    return Card(
      color: Colors.grey.shade900,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MovieDetailScreen(movie: movie),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster
            Expanded(
              child: movie.posterPath != null
                  ? CachedNetworkImage(
                imageUrl: 'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (_, __) => Container(
                  color: Colors.grey.shade800,
                  child: Icon(Icons.movie, size: 50, color: Colors.grey),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: Colors.grey.shade800,
                  child: Icon(Icons.movie, size: 50, color: Colors.grey),
                ),
              )
                  : Container(
                color: Colors.grey.shade800,
                child: Icon(Icons.movie, size: 50, color: Colors.grey),
              ),
            ),

            // Info
            Padding(
              padding: EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '${movie.releaseYear}',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getStatusColor(movie.status),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          movie.status.toUpperCase(),
                          style: TextStyle(fontSize: 8, color: Colors.white),
                        ),
                      ),
                      Spacer(),
                      if (movie.userRating > 0)
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 14),
                            Text(
                              movie.userRating.toStringAsFixed(1),
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'watchlist': return Colors.blue;
      case 'watching': return Colors.orange;
      case 'watched': return Colors.green;
      case 'dropped': return Colors.red;
      default: return Colors.grey;
    }
  }

  void _showSearchResults(MovieProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: 500,
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search Results',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '${provider.searchResults.length} movies found',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 16),
            Expanded(
              child: provider.searchResults.isEmpty
                  ? Center(child: Text('No results found'))
                  : ListView.builder(
                itemCount: provider.searchResults.length,
                itemBuilder: (context, index) {
                  final movie = provider.searchResults[index];
                  return ListTile(
                    leading: movie.posterPath != null
                        ? CachedNetworkImage(
                      imageUrl: 'https://image.tmdb.org/t/p/w92${movie.posterPath}',
                      width: 45,
                      height: 68,
                      fit: BoxFit.cover,
                    )
                        : Icon(Icons.movie, size: 45),
                    title: Text(movie.title),
                    subtitle: Text(movie.releaseYear.toString()),
                    trailing: Icon(Icons.add),
                    onTap: () async {
                      await provider.addMovie(movie);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Added to your list!')),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}