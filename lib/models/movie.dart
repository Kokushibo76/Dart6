import 'package:hive/hive.dart';

part 'movie.g.dart';

@HiveType(typeId: 0)
class Movie extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  String title;
  
  @HiveField(2)
  String? description;
  
  @HiveField(3)
  int? year;
  
  @HiveField(4)
  double? rating;
  
  @HiveField(5)
  bool isWatched;
  
  @HiveField(6)
  DateTime createdAt;

  Movie({
    required this.id,
    required this.title,
    this.description,
    this.year,
    this.rating,
    this.isWatched = false,
    required this.createdAt,
  });
}