// home_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitial()) {
    on<LoadHomeData>((event, emit) async {
      emit(HomeLoading());

      try {
        // Simulate data loading
        await Future.delayed(Duration(seconds: 1));
        emit(HomeLoaded(event.welcomeText));
      } catch (e) {
        emit(HomeError(event.errorText));
      }
    });
  }
}
