import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/movie_provider.dart';
import '../models/movie_models.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({Key? key, required this.movie}) : super(key: key);

  @override
  _MovieDetailScreenState createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  double _userRating = 0;
  TextEditingController _reviewController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _userRating = widget.movie.userRating;
    _reviewController.text = widget.movie.userReview;
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _saveRating() async {
    final provider = context.read<MovieProvider>();
    await provider.rateMovie(
      widget.movie.id,
      _userRating,
      review: _reviewController.text.isEmpty ? null : _reviewController.text,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Rating saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar
          SliverAppBar(
            expandedHeight: 300,
            backgroundColor: Colors.deepPurple,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.movie.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: widget.movie.backdropPath != null
                  ? CachedNetworkImage(
                imageUrl: 'https://image.tmdb.org/t/p/w1280${widget.movie.backdropPath}',
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: Colors.grey.shade800,
                  child: Icon(Icons.movie, size: 80, color: Colors.grey),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: Colors.grey.shade800,
                  child: Icon(Icons.movie, size: 80, color: Colors.grey),
                ),
              )
                  : Container(
                color: Colors.grey.shade800,
                child: Icon(Icons.movie, size: 80, color: Colors.grey),
              ),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.share),
                onPressed: () {
                  // Share movie
                },
              ),
            ],
          ),

          // Content
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & Year
                    Text(
                      widget.movie.title,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${widget.movie.releaseYear} • ${widget.movie.runtime} min',
                      style: TextStyle(color: Colors.grey),
                    ),
                    SizedBox(height: 8),

                    // Rating
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 20),
                        SizedBox(width: 4),
                        Text(
                          widget.movie.rating.toStringAsFixed(1),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusColor(widget.movie.status),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.movie.status.toUpperCase(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Genres
                    Wrap(
                      spacing: 8,
                      children: widget.movie.genres.map((genre) {
                        return Chip(
                          label: Text(genre),
                          backgroundColor: Colors.deepPurple.withOpacity(0.3),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 16),

                    // Overview
                    if (widget.movie.overview.isNotEmpty) ...[
                      Text(
                        'Overview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        widget.movie.overview,
                        style: TextStyle(height: 1.5),
                      ),
                      SizedBox(height: 16),
                    ],

                    // Cast
                    if (widget.movie.cast.isNotEmpty) ...[
                      Text(
                        'Cast',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: widget.movie.cast.map((actor) {
                          return Chip(
                            label: Text(actor),
                            backgroundColor: Colors.grey.shade800,
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 16),
                    ],

                    // Director
                    if (widget.movie.director != null) ...[
                      Text(
                        'Director',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(widget.movie.director!),
                      SizedBox(height: 16),
                    ],

                    // User Rating
                    Divider(),
                    Text(
                      'Your Rating',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            value: _userRating,
                            onChanged: (v) {
                              setState(() => _userRating = v);
                            },
                            min: 0,
                            max: 10,
                            divisions: 20,
                            activeColor: Colors.deepPurple,
                            label: _userRating.toStringAsFixed(1),
                          ),
                        ),
                        Text(
                          _userRating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                        SizedBox(width: 8),
                      ],
                    ),
                    SizedBox(height: 8),

                    // Review
                    TextField(
                      controller: _reviewController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Write a review...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),

                    // Save Rating
                    ElevatedButton(
                      onPressed: _saveRating,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        minimumSize: Size(double.infinity, 45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text('Save Rating & Review'),
                    ),
                    SizedBox(height: 8),

                    // Status change
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _updateStatus('watchlist'),
                            icon: Icon(Icons.playlist_add),
                            label: Text('Watchlist'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.movie.status == 'watchlist'
                                  ? Colors.deepPurple
                                  : Colors.grey.shade800,
                              minimumSize: Size(double.infinity, 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _updateStatus('watching'),
                            icon: Icon(Icons.play_arrow),
                            label: Text('Watching'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.movie.status == 'watching'
                                  ? Colors.deepPurple
                                  : Colors.grey.shade800,
                              minimumSize: Size(double.infinity, 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _updateStatus('watched'),
                            icon: Icon(Icons.check_circle),
                            label: Text('Watched'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.movie.status == 'watched'
                                  ? Colors.deepPurple
                                  : Colors.grey.shade800,
                              minimumSize: Size(double.infinity, 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),

                    // Remove button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _removeMovie(),
                        icon: Icon(Icons.delete),
                        label: Text('Remove from List'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  void _updateStatus(String status) async {
    final provider = context.read<MovieProvider>();
    await provider.updateStatus(widget.movie.id, status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Status updated to $status'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  void _removeMovie() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove Movie'),
        content: Text('Are you sure you want to remove "${widget.movie.title}" from your list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Remove'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final provider = context.read<MovieProvider>();
      await provider.removeMovie(widget.movie.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Removed "${widget.movie.title}"'),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.pop(context, true);
    }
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
}