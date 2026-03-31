import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_daftar_movie/models/movie.dart';
import 'package:flutter_daftar_movie/screens/detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<Movie> _favoriteMovies = [];

  @override
  void initState() {
    super.initState();
    _loadFavoriteMovies();
  }

  Future<void> _loadFavoriteMovies() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> favoriteMovieIds =
        prefs.getStringList('favoriteMovies') ?? [];

    final List<Movie> loadedMovies = favoriteMovieIds
        .map((id) {
          final String? movieJson = prefs.getString('movie_$id');
          if (movieJson != null && movieJson.isNotEmpty) {
            final Map<String, dynamic> movieData = jsonDecode(movieJson);
            return Movie.fromJson(movieData);
          }
          return null;
        })
        .where((movie) => movie != null)
        .cast<Movie>()
        .toList();

    setState(() {
      _favoriteMovies = loadedMovies;
    });
  }

  Future<void> _goToDetail(Movie movie) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailScreen(movie: movie)),
    );
    
    _loadFavoriteMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Movies')),
      body: _favoriteMovies.isEmpty
          ? const Center(
              child: Text(
                'Belum ada film favorit 😢',
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: _favoriteMovies.length,
              itemBuilder: (context, index) {
                final movie = _favoriteMovies[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 10,
                  ),
                  child: Card(
                    child: ListTile(
                      leading: Image.network(
                        movie.posterPath != ''
                            ? 'https://image.tmdb.org/t/p/w200${movie.posterPath}'
                            : 'https://via.placeholder.com/200?text=No+Image',
                        width: 60,
                        fit: BoxFit.cover,
                      ),
                      title: Text(movie.title),
                      subtitle: Text(movie.releaseDate),
                      trailing: const Icon(Icons.favorite, color: Colors.red),
                      onTap: () => _goToDetail(movie),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
