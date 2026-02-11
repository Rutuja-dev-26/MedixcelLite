import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final String selectedLanguage;

  const SettingsLoaded({required this.selectedLanguage});

  @override
  List<Object?> get props => [selectedLanguage];
}

class LocationUpdated extends SettingsState {
  final Position location;

  const LocationUpdated(this.location);

  @override
  List<Object?> get props => [location];
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}
