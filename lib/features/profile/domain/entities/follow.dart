// lib/features/profile/domain/entities/follow.dart
import 'package:equatable/equatable.dart';
import 'package:petropal/features/profile/domain/entities/account.dart';

class Follow extends Equatable {
  final String followId;
  final Account follower;
  final Account following;
  final DateTime createdAt;

  const Follow({
    required this.followId,
    required this.follower,
    required this.following,
    required this.createdAt,
  });

  @override
  List<Object> get props => [followId, follower, following, createdAt];
}