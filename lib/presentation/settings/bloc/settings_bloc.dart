import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final box = GetStorage();

  SettingsBloc() : super(SettingsInitial()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<ChangeLanguageEvent>(_onChangeLanguage);
    on<FetchLocationEvent>(_onFetchLocation);
  }

  void _onLoadSettings(
      LoadSettingsEvent event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    try {
      final selectedLanguage = box.read('selectedLanguageOption') ?? 'english';
      emit(SettingsLoaded(selectedLanguage: selectedLanguage));
    } catch (e) {
      emit(SettingsError("Failed to load settings"));
    }
  }

  void _onChangeLanguage(
      ChangeLanguageEvent event, Emitter<SettingsState> emit) async {
    try {
      final lang = event.languageCode == 'hindi' ? 'hindi' : 'english';
      box.write('selectedLanguageOption', lang);
      emit(SettingsLoaded(selectedLanguage: lang));
    } catch (e) {
      emit(SettingsError("Failed to change language"));
    }
  }

  void _onFetchLocation(
      FetchLocationEvent event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Location services disabled');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission permanently denied');
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      emit(LocationUpdated(position)); // ✅ new state
    } catch (e) {
      emit(SettingsError("Error fetching location: ${e.toString()}"));
    }
  }
}
