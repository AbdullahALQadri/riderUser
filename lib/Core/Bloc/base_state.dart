import 'package:equatable/equatable.dart';

/// Base class for all Cubit/Bloc states in the application.
///
/// All states should extend this class to ensure consistent
/// behavior with Equatable for proper state comparison.
///
/// Example:
/// ```dart
/// abstract class MyFeatureState extends BaseState {}
///
/// class MyFeatureInitial extends MyFeatureState {}
///
/// class MyFeatureLoading extends MyFeatureState {}
///
/// class MyFeatureSuccess extends MyFeatureState {
///   final MyData data;
///   MyFeatureSuccess(this.data);
///   @override
///   List<Object?> get props => [data];
/// }
///
/// class MyFeatureError extends MyFeatureState {
///   final String message;
///   MyFeatureError(this.message);
///   @override
///   List<Object?> get props => [message];
/// }
/// ```
abstract class BaseState extends Equatable {
  const BaseState();

  @override
  List<Object?> get props => [];
}

/// Generic initial state for cubits.
class InitialState extends BaseState {
  const InitialState();
}

/// Generic loading state for cubits.
class LoadingState extends BaseState {
  const LoadingState();
}

/// Generic success state with typed data.
class SuccessState<T> extends BaseState {
  final T data;

  const SuccessState(this.data);

  @override
  List<Object?> get props => [data];
}

/// Generic error state with message.
class ErrorState extends BaseState {
  final String message;

  const ErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

/// A state that represents an empty/no data condition.
class EmptyState extends BaseState {
  final String? message;

  const EmptyState({this.message});

  @override
  List<Object?> get props => [message];
}

/// A state that represents paginated data.
class PaginatedState<T> extends BaseState {
  final List<T> items;
  final int currentPage;
  final bool hasMorePages;
  final bool isLoadingMore;

  const PaginatedState({
    required this.items,
    this.currentPage = 1,
    this.hasMorePages = true,
    this.isLoadingMore = false,
  });

  PaginatedState<T> copyWith({
    List<T>? items,
    int? currentPage,
    bool? hasMorePages,
    bool? isLoadingMore,
  }) {
    return PaginatedState<T>(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasMorePages: hasMorePages ?? this.hasMorePages,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [items, currentPage, hasMorePages, isLoadingMore];
}
