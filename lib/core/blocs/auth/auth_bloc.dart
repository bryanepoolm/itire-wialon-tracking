import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:tracking_app_itire/core/domain/usecases/auth_usecase.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthUsecase usecase;

  AuthBloc({required this.usecase}) : super(AuthInitial()) {
    on<StartAuth>(_onStartAuth);
  }

  Future<void> _onStartAuth(StartAuth event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await usecase.doAuth();
      response.fold(
        (l) => emit(AuthError(l.errorMessage)),
        (r) => emit(AuthSuccess()),
      );
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
