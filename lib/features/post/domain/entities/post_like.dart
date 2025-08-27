import 'package:equatable/equatable.dart';

class PostLike extends Equatable {
  final String userName;
  final DateTime createdAt;

  const PostLike({
    required this.userName,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [userName, createdAt];
}