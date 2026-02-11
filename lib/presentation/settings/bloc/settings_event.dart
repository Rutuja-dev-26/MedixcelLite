import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

// Event to fetch current language
class LoadSettingsEvent extends SettingsEvent {}

// Event to change language
class ChangeLanguageEvent extends SettingsEvent {
  final String languageCode; // 'en' or 'hi'
  const ChangeLanguageEvent(this.languageCode);

  @override
  List<Object?> get props => [languageCode];
}

// Event to fetch location
class FetchLocationEvent extends SettingsEvent {}
