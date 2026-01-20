import 'package:flutter/material.dart';
import 'package:kinopoisk_mini/models/movie.dart';
import 'package:kinopoisk_mini/screens/add_edit_movie_screen.dart';
import 'package:kinopoisk_mini/services/movie_service.dart';

class MovieListScreen extends StatefulWidget {
  const MovieListScreen({super.key});

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  final MovieService _movieService = MovieService();
  List<Movie> _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final movies = await _movieService.getAllMovies();
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showDeleteConfirmationDialog(Movie movie) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить фильм'),
        content: Text('Вы уверены, что хотите удалить "${movie.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Удалить',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (result == true) {
      await _deleteMovie(movie.id);
    }
  }

  Future<void> _deleteMovie(String id) async {
    try {
      await _movieService.deleteMovie(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Фильм удален'),
          duration: Duration(seconds: 2),
        ),
      );
      await _loadMovies();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка при удалении'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showDeleteAllDialog() async {
    if (_movies.isEmpty) return;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить все фильмы'),
        content: const Text('Вы уверены, что хотите удалить все фильмы? Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Удалить все',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (result == true) {
      await _deleteAllMovies();
    }
  }

  Future<void> _deleteAllMovies() async {
    try {
      await _movieService.deleteAllMovies();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Все фильмы удалены'),
          duration: Duration(seconds: 2),
        ),
      );
      await _loadMovies();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ошибка при удалении'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _toggleWatched(String id) async {
    await _movieService.toggleWatched(id);
    await _loadMovies();
  }

  void _navigateToEditScreen(Movie movie) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditMovieScreen(movie: movie),
      ),
    );
    await _loadMovies();
  }

  Widget _buildMovieCard(Movie movie) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: () => _navigateToEditScreen(movie),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Левая часть - иконка статуса
              Column(
                children: [
                  IconButton(
                    icon: Icon(
                      movie.isWatched
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: movie.isWatched ? Colors.green : Colors.grey,
                      size: 28,
                    ),
                    onPressed: () => _toggleWatched(movie.id),
                  ),
                  if (movie.rating != null)
                    Chip(
                      label: Text(
                        '${movie.rating}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: Colors.deepPurple.shade100,
                    ),
                ],
              ),
              
              const SizedBox(width: 12),
              
              // Центральная часть - информация о фильме
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            movie.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              decoration: movie.isWatched
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: movie.isWatched ? Colors.grey : Colors.black,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () => _navigateToEditScreen(movie),
                          tooltip: 'Редактировать',
                        ),
                      ],
                    ),
                    
                    if (movie.year != null)
                      Text(
                        'Год: ${movie.year}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    
                    if (movie.description != null && movie.description!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          movie.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Добавлен: ${_formatDate(movie.createdAt)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Правая часть - кнопка удаления
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _showDeleteConfirmationDialog(movie),
                tooltip: 'Удалить',
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
           '${date.month.toString().padLeft(2, '0')}.'
           '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kinopoisk Mini'),
        backgroundColor: Colors.deepPurple,
        actions: [
          if (_movies.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _showDeleteAllDialog,
              tooltip: 'Удалить все',
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMovies,
            tooltip: 'Обновить',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _movies.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.movie_creation_outlined,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Список фильмов пуст',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Нажмите + чтобы добавить фильм',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadMovies,
                  child: ListView.builder(
                    itemCount: _movies.length,
                    itemBuilder: (context, index) {
                      final movie = _movies[index];
                      return _buildMovieCard(movie);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditMovieScreen(),
            ),
          );
          await _loadMovies();
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add),
      ),
    );
  }
}