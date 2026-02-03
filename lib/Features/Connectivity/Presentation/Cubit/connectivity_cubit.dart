import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Connectivity states
abstract class ConnectivityState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ConnectivityInitial extends ConnectivityState {}

class ConnectivityOnline extends ConnectivityState {}

class ConnectivityOffline extends ConnectivityState {}

/// Cubit that tracks internet connectivity in real-time.
class ConnectivityCubit extends Cubit<ConnectivityState> {
  late final StreamSubscription<InternetStatus> _subscription;

  ConnectivityCubit() : super(ConnectivityInitial()) {
    _subscription = InternetConnection().onStatusChange.listen((status) {
      if (status == InternetStatus.connected) {
        emit(ConnectivityOnline());
      } else {
        emit(ConnectivityOffline());
      }
    });
  }

  /// Check current connectivity status on demand.
  Future<bool> get isConnected async {
    return await InternetConnection().hasInternetAccess;
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
