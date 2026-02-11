// home_event.dart
abstract class HomeEvent {}

class LoadHomeData extends HomeEvent {
  final String welcomeText;
  final String errorText;

  LoadHomeData({required this.welcomeText, required this.errorText});
}
