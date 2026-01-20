import 'package:flutter/material.dart';
import 'package:kinopoisk_mini/models/movie.dart';
import 'package:kinopoisk_mini/services/movie_service.dart';

class AddEditMovieScreen extends StatefulWidget {
  final Movie? movie;

  const AddEditMovieScreen({super.key, this.movie});

  @override
  State<AddEditMovieScreen> createState() => _AddEditMovieScreenState();
}

class _AddEditMovieScreenState extends State<AddEditMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  final MovieService _movieService = MovieService();
  
  late final bool _isEditMode;
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _ratingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.movie != null;
    
    if (_isEditMode) {
      _titleController.text = widget.movie!.title;
      _descriptionController.text = widget.movie!.description ?? '';
      _yearController.text = widget.movie!.year?.toString() ?? '';
      _ratingController.text = widget.movie!.rating?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _yearController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    return _formKey.currentState?.validate() ?? false;
  }

  Future<void> _saveMovie() async {
    if (!_validateForm()) return;

    try {
      if (_isEditMode) {
        await _movieService.updateMovie(
          id: widget.movie!.id,
          title: _titleController.text,
          description: _descriptionController.text.isNotEmpty
              ? _descriptionController.text
              : null,
          year: _yearController.text.isNotEmpty
              ? int.tryParse(_yearController.text)
              : null,
          rating: _ratingController.text.isNotEmpty
              ? double.tryParse(_ratingController.text)
              : null,
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Фильм обновлен'),
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        await _movieService.addMovie(
          title: _titleController.text,
          description: _descriptionController.text.isNotEmpty
              ? _descriptionController.text
              : null,
          year: _yearController.text.isNotEmpty
              ? int.tryParse(_yearController.text)
              : null,
          rating: _ratingController.text.isNotEmpty
              ? double.tryParse(_ratingController.text)
              : null,
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Фильм добавлен'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteMovie() async {
    if (!_isEditMode) return;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить фильм'),
        content: Text('Вы уверены, что хотите удалить "${widget.movie!.title}"?'),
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

    if (result == true && mounted) {
      await _movieService.deleteMovie(widget.movie!.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Фильм удален'),
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Редактировать фильм' : 'Добавить фильм'),
        backgroundColor: Colors.deepPurple,
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteMovie,
              tooltip: 'Удалить фильм',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Название фильма *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.movie),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите название фильма';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(
                  labelText: 'Год выпуска',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                  hintText: '2024',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final year = int.tryParse(value);
                    if (year == null) {
                      return 'Введите корректный год';
                    }
                    if (year < 1888 || year > DateTime.now().year + 5) {
                      return 'Введите реальный год';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _ratingController,
                decoration: const InputDecoration(
                  labelText: 'Ваша оценка (0-10)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.star),
                  hintText: '8.5',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final rating = double.tryParse(value);
                    if (rating == null) {
                      return 'Введите число';
                    }
                    if (rating < 0 || rating > 10) {
                      return 'Оценка должна быть от 0 до 10';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Описание',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 32),
              
              ElevatedButton(
                onPressed: _saveMovie,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  _isEditMode ? 'Обновить фильм' : 'Добавить фильм',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 16),
              
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Отмена'),
              ),
              
              if (_isEditMode) ...[
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 10),
                Text(
                  'Информация о фильме',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                ListTile(
                  leading: const Icon(Icons.calendar_today, size: 20),
                  title: const Text('Дата добавления'),
                  subtitle: Text(
                    '${widget.movie!.createdAt.day.toString().padLeft(2, '0')}.'
                    '${widget.movie!.createdAt.month.toString().padLeft(2, '0')}.'
                    '${widget.movie!.createdAt.year}',
                  ),
                ),
                ListTile(
                  leading: Icon(
                    widget.movie!.isWatched ? Icons.check_circle : Icons.visibility_off,
                    size: 20,
                    color: widget.movie!.isWatched ? Colors.green : Colors.grey,
                  ),
                  title: const Text('Статус просмотра'),
                  subtitle: Text(
                    widget.movie!.isWatched ? 'Просмотрено' : 'Не просмотрено',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}