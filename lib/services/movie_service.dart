import 'package:hive/hive.dart';
import 'package:kinopoisk_mini/models/movie.dart';
import 'package:uuid/uuid.dart';

class MovieService {
  static const String _boxName = 'movies';
  final Uuid _uuid = const Uuid();
  Box<Movie>? _box;

  Future<Box<Movie>> _getBox() async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox<Movie>(_boxName);
    }
    return _box!;
  }

  Future<List<Movie>> getAllMovies() async {
    final box = await _getBox();
    return box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<Movie> addMovie({
    required String title,
    String? description,
    int? year,
    double? rating,
  }) async {
    final box = await _getBox();
    
    final movie = Movie(
      id: _uuid.v4(),
      title: title,
      description: description,
      year: year,
      rating: rating,
      createdAt: DateTime.now(),
    );
    
    await box.put(movie.id, movie);
    return movie;
  }

  Future<void> updateMovie({
    required String id,
    required String title,
    String? description,
    int? year,
    double? rating,
  }) async {
    final box = await _getBox();
    final movie = box.get(id);
    
    if (movie != null) {
      movie.title = title;
      movie.description = description;
      movie.year = year;
      movie.rating = rating;
      await movie.save();
    }
  }

  Future<void> deleteMovie(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }

  Future<void> deleteAllMovies() async {
    final box = await _getBox();
    await box.clear();
  }

  Future<void> toggleWatched(String id) async {
    final box = await _getBox();
    final movie = box.get(id);
    
    if (movie != null) {
      movie.isWatched = !movie.isWatched;
      await movie.save();
    }
  }

  Future<Movie?> getMovie(String id) async {
    final box = await _getBox();
    return box.get(id);
  }
}