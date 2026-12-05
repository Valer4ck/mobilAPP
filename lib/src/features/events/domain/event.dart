import 'package:equatable/equatable.dart';

class Event extends Equatable {
  final int? id;
  final String title;
  final String description;
  final DateTime date;

  const Event({
    this.id,
    required this.title,
    required this.description,
    required this.date,
  });

  @override
  List<Object?> get props => [id, title, description, date];
}