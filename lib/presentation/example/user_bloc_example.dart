/// UI LAYER - ISHLATISH NAMUNASI
/// 
/// Bu misol Bloc/Cubit da qanday ishlatishni ko'rsatadi

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_api_service/core/error/failures.dart';
import 'package:new_api_service/data/repositories/repository_example.dart';

/// State
sealed class UserState {}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final User user;
  UserLoaded(this.user);
}

class UserError extends UserState {
  final String message;
  UserError(this.message);
}

/// Event
sealed class UserEvent {}

class GetUserEvent extends UserEvent {
  final String userId;
  GetUserEvent(this.userId);
}

class CreateUserEvent extends UserEvent {
  final String name;
  final String email;
  CreateUserEvent(this.name, this.email);
}

/// Bloc
class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepositoryExample repository;

  UserBloc(this.repository) : super(UserInitial()) {
    on<GetUserEvent>(_onGetUser);
    on<CreateUserEvent>(_onCreateUser);
  }

  Future<void> _onGetUser(GetUserEvent event, Emitter<UserState> emit) async {
    emit(UserLoading());

    final result = await repository.getUser(event.userId);

    result.fold(
      (failure) {
        // Failure'ni user-friendly message'ga aylantirish
        final message = _getFailureMessage(failure);
        emit(UserError(message));
      },
      (user) {
        emit(UserLoaded(user));
      },
    );
  }

  Future<void> _onCreateUser(
    CreateUserEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());

    final result = await repository.createUser(
      name: event.name,
      email: event.email,
    );

    result.fold(
      (failure) {
        final message = _getFailureMessage(failure);
        emit(UserError(message));
      },
      (user) {
        emit(UserLoaded(user));
      },
    );
  }

  /// Failure'ni user-friendly message'ga aylantirish
  /// Localization bu yerda amalga oshiriladi
  String _getFailureMessage(Failure failure) {
    return switch (failure) {
      UnauthorizedFailure() => 'Iltimos, qaytadan tizimga kiring',
      ValidationFailure() => failure.message,
      NotFoundFailure() => 'Ma\'lumot topilmadi',
      ServerFailure() => 'Server xatosi. Iltimos, qayta urinib ko\'ring',
      NetworkFailure() => 'Internet aloqasi yo\'q',
      ForbiddenFailure() => 'Sizda ruxsat yo\'q',
      UnknownFailure() => 'Noma\'lum xato yuz berdi',
    };
  }
}

/// Widget misoli
/*
class UserPage extends StatelessWidget {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => UserBloc(di<UserRepositoryExample>())
        ..add(GetUserEvent('1')),
      child: Scaffold(
        appBar: AppBar(title: const Text('User')),
        body: BlocBuilder<UserBloc, UserState>(
          builder: (context, state) {
            return switch (state) {
              UserInitial() => const Center(child: Text('Initial')),
              UserLoading() => const Center(child: CircularProgressIndicator()),
              UserLoaded(:final user) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Name: ${user.name}'),
                      Text('Email: ${user.email}'),
                    ],
                  ),
                ),
              UserError(:final message) => Center(
                  child: Text(
                    message,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
            };
          },
        ),
      ),
    );
  }
}
*/
