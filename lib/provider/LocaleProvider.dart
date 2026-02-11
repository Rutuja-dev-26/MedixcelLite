import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class LocaleProvider extends ChangeNotifier {
  //late bool _isLanguageChangeEnabled;
  late Locale _locale;

  LocaleProvider() {
    //_isLanguageChangeEnabled = GetStorage().read("selectedLanguageOption") ?? false;
    _locale = getSelectedLocal();
    //_locale = Locale('hi') ;
  }

  Locale get locale => _locale;

  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners(); // Rebuild MaterialApp
  }

  Locale  getSelectedLocal (){
    final box = GetStorage();
    String? selectedOption = box.read('selectedLanguageOption');
    if (selectedOption == null) {
      selectedOption = "None";
    }

    ValueNotifier<String?> selectedOptionNotifier = ValueNotifier<String?>(selectedOption);
    var newLocale;
    if (selectedOptionNotifier.value=='hindi') {
      newLocale = Locale('hi');
    }
    /*else if (selectedOptionNotifier.value=='bengali') {
  newLocale = Locale('bn');
  }*/
    else {
      newLocale = Locale('en');
    }
    return newLocale;
  }

}
