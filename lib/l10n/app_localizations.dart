import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi')
  ];

  /// No description provided for @login_username_hint.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get login_username_hint;

  /// No description provided for @login_password_hint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get login_password_hint;

  /// No description provided for @login_button.
  ///
  /// In en, this message translates to:
  /// **'LOGIN'**
  String get login_button;

  /// No description provided for @login_powered_by.
  ///
  /// In en, this message translates to:
  /// **'Powered By Medixcel Lite ©'**
  String get login_powered_by;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home Page'**
  String get homeTitle;

  /// No description provided for @welcomeHome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Home Page!'**
  String get welcomeHome;

  /// No description provided for @failedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data'**
  String get failedToLoad;

  /// No description provided for @defaultMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get defaultMessage;

  /// No description provided for @patientRegistrationForm.
  ///
  /// In en, this message translates to:
  /// **'Patient Registration Form'**
  String get patientRegistrationForm;

  /// No description provided for @patientCheckupForm.
  ///
  /// In en, this message translates to:
  /// **'Patient Check-up Form  '**
  String get patientCheckupForm;

  /// No description provided for @doctorVisitForm.
  ///
  /// In en, this message translates to:
  /// **'Doctor Visit Form'**
  String get doctorVisitForm;

  /// No description provided for @pharmacyForm.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy Form'**
  String get pharmacyForm;

  /// No description provided for @cbacForm.
  ///
  /// In en, this message translates to:
  /// **'CBAC Form'**
  String get cbacForm;

  /// No description provided for @ancForm.
  ///
  /// In en, this message translates to:
  /// **'ANC Form'**
  String get ancForm;

  /// No description provided for @villageInfo.
  ///
  /// In en, this message translates to:
  /// **'Village Info'**
  String get villageInfo;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon...'**
  String get comingSoon;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @webDashboard.
  ///
  /// In en, this message translates to:
  /// **'Web Dashboard'**
  String get webDashboard;

  /// No description provided for @staffManagement.
  ///
  /// In en, this message translates to:
  /// **'Staff Management'**
  String get staffManagement;

  /// No description provided for @inventoryManagement.
  ///
  /// In en, this message translates to:
  /// **'Inventory Management'**
  String get inventoryManagement;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @registrationType.
  ///
  /// In en, this message translates to:
  /// **'Registration Type'**
  String get registrationType;

  /// No description provided for @newText.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newText;

  /// No description provided for @followup.
  ///
  /// In en, this message translates to:
  /// **'Followup'**
  String get followup;

  /// No description provided for @salutation.
  ///
  /// In en, this message translates to:
  /// **'Salutation'**
  String get salutation;

  /// No description provided for @master.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get master;

  /// No description provided for @mr.
  ///
  /// In en, this message translates to:
  /// **'Mr'**
  String get mr;

  /// No description provided for @miss.
  ///
  /// In en, this message translates to:
  /// **'Miss'**
  String get miss;

  /// No description provided for @mrs.
  ///
  /// In en, this message translates to:
  /// **'Mrs'**
  String get mrs;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterFullName;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @mobileNo.
  ///
  /// In en, this message translates to:
  /// **'Mobile No'**
  String get mobileNo;

  /// No description provided for @enterMobileNo.
  ///
  /// In en, this message translates to:
  /// **'Enter your Mobile Number'**
  String get enterMobileNo;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @enterAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your full address'**
  String get enterAddress;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @masterPleaseSelectRegistrationType.
  ///
  /// In en, this message translates to:
  /// **'Please select Registration Type'**
  String get masterPleaseSelectRegistrationType;

  /// No description provided for @masterPleaseSelectSalutation.
  ///
  /// In en, this message translates to:
  /// **'Please select Salutation'**
  String get masterPleaseSelectSalutation;

  /// No description provided for @masterPleaseEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter Full Name'**
  String get masterPleaseEnterFullName;

  /// No description provided for @masterPleaseSelectDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Please select Date of Birth'**
  String get masterPleaseSelectDateOfBirth;

  /// No description provided for @masterPleaseSelectGender.
  ///
  /// In en, this message translates to:
  /// **'Please select Gender'**
  String get masterPleaseSelectGender;

  /// No description provided for @masterPleaseEnterMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter Mobile Number'**
  String get masterPleaseEnterMobileNumber;

  /// No description provided for @masterPleaseEnterAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter Address'**
  String get masterPleaseEnterAddress;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @patientRegistered.
  ///
  /// In en, this message translates to:
  /// **'Patient Registered'**
  String get patientRegistered;

  /// No description provided for @registrationNumberOf.
  ///
  /// In en, this message translates to:
  /// **'Registration number of'**
  String get registrationNumberOf;

  /// No description provided for @isText.
  ///
  /// In en, this message translates to:
  /// **'is'**
  String get isText;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @masterPleaseEnterValidMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid mobile number'**
  String get masterPleaseEnterValidMobileNumber;

  /// No description provided for @patientName.
  ///
  /// In en, this message translates to:
  /// **'Patient Name'**
  String get patientName;

  /// No description provided for @regId.
  ///
  /// In en, this message translates to:
  /// **'Reg Id'**
  String get regId;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature (°F)'**
  String get temperature;

  /// No description provided for @spo2.
  ///
  /// In en, this message translates to:
  /// **'SpO2'**
  String get spo2;

  /// No description provided for @bpSystolic.
  ///
  /// In en, this message translates to:
  /// **'BP - Systolic (mm Hg)'**
  String get bpSystolic;

  /// No description provided for @bpDiastolic.
  ///
  /// In en, this message translates to:
  /// **'BP - Diastolic (mm Hg)'**
  String get bpDiastolic;

  /// No description provided for @pulse.
  ///
  /// In en, this message translates to:
  /// **'Pulse /minute'**
  String get pulse;

  /// No description provided for @respiration.
  ///
  /// In en, this message translates to:
  /// **'Respiration rate /minute'**
  String get respiration;

  /// No description provided for @enterTemperature.
  ///
  /// In en, this message translates to:
  /// **'Enter temperature'**
  String get enterTemperature;

  /// No description provided for @enterSpO2.
  ///
  /// In en, this message translates to:
  /// **'Enter SpO2'**
  String get enterSpO2;

  /// No description provided for @enterBPSystolic.
  ///
  /// In en, this message translates to:
  /// **'Enter systolic BP'**
  String get enterBPSystolic;

  /// No description provided for @enterBPDiastolic.
  ///
  /// In en, this message translates to:
  /// **'Enter diastolic BP'**
  String get enterBPDiastolic;

  /// No description provided for @enterPulse.
  ///
  /// In en, this message translates to:
  /// **'Enter pulse rate'**
  String get enterPulse;

  /// No description provided for @enterRespiration.
  ///
  /// In en, this message translates to:
  /// **'Enter respiration rate'**
  String get enterRespiration;

  /// No description provided for @bslR.
  ///
  /// In en, this message translates to:
  /// **'BSL(R)'**
  String get bslR;

  /// No description provided for @enterBSLR.
  ///
  /// In en, this message translates to:
  /// **'Enter BSL(R)'**
  String get enterBSLR;

  /// No description provided for @vision.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get vision;

  /// No description provided for @colourVision.
  ///
  /// In en, this message translates to:
  /// **'Colour Vision'**
  String get colourVision;

  /// No description provided for @cataract.
  ///
  /// In en, this message translates to:
  /// **'Cataract'**
  String get cataract;

  /// No description provided for @rs.
  ///
  /// In en, this message translates to:
  /// **'RS'**
  String get rs;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @abnormal.
  ///
  /// In en, this message translates to:
  /// **'Abnormal'**
  String get abnormal;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @enterNCDNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter NCD Number'**
  String get enterNCDNumber;

  /// No description provided for @enterComplaints.
  ///
  /// In en, this message translates to:
  /// **'Enter Complaints'**
  String get enterComplaints;

  /// No description provided for @enterNurseNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Nurse Number'**
  String get enterNurseNumber;

  /// No description provided for @enterNikshayNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Nikshay Number'**
  String get enterNikshayNumber;

  /// No description provided for @cvs.
  ///
  /// In en, this message translates to:
  /// **'CVS'**
  String get cvs;

  /// No description provided for @cns.
  ///
  /// In en, this message translates to:
  /// **'CNS'**
  String get cns;

  /// No description provided for @pa.
  ///
  /// In en, this message translates to:
  /// **'P/A'**
  String get pa;

  /// No description provided for @ncdNumber.
  ///
  /// In en, this message translates to:
  /// **'NCD Number'**
  String get ncdNumber;

  /// No description provided for @complaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints'**
  String get complaints;

  /// No description provided for @nurseNumber.
  ///
  /// In en, this message translates to:
  /// **'Nurse Number'**
  String get nurseNumber;

  /// No description provided for @nikshayNumber.
  ///
  /// In en, this message translates to:
  /// **'Nikshay Number'**
  String get nikshayNumber;

  /// No description provided for @todaysVisit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Visit ({count})'**
  String todaysVisit(Object count);

  /// No description provided for @noDataFound.
  ///
  /// In en, this message translates to:
  /// **'No Data Found'**
  String get noDataFound;

  /// No description provided for @regDate.
  ///
  /// In en, this message translates to:
  /// **'Reg Date'**
  String get regDate;

  /// No description provided for @action.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get action;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageHindi;

  /// No description provided for @languageBengali.
  ///
  /// In en, this message translates to:
  /// **'Bengali'**
  String get languageBengali;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @change_language.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get change_language;

  /// No description provided for @update_location.
  ///
  /// In en, this message translates to:
  /// **'Update Location'**
  String get update_location;

  /// No description provided for @update_app.
  ///
  /// In en, this message translates to:
  /// **'Update App'**
  String get update_app;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @totalPatientRecords.
  ///
  /// In en, this message translates to:
  /// **'Total Patient Records'**
  String get totalPatientRecords;

  /// No description provided for @totalPatientRecordsSynced.
  ///
  /// In en, this message translates to:
  /// **'Total Patient Records Synced'**
  String get totalPatientRecordsSynced;

  /// No description provided for @totalPatientRecordsUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Total Patient Records Unsynced'**
  String get totalPatientRecordsUnsynced;

  /// No description provided for @totalFollowUpRecords.
  ///
  /// In en, this message translates to:
  /// **'Total Follow-Up Records'**
  String get totalFollowUpRecords;

  /// No description provided for @totalFollowUpRecordsSynced.
  ///
  /// In en, this message translates to:
  /// **'Total Follow-Up Records Synced'**
  String get totalFollowUpRecordsSynced;

  /// No description provided for @totalFollowUpRecordsUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Total Follow-Up Records Unsynced'**
  String get totalFollowUpRecordsUnsynced;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @enterAge.
  ///
  /// In en, this message translates to:
  /// **'Enter age'**
  String get enterAge;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height (CM)'**
  String get height;

  /// No description provided for @enterHeight.
  ///
  /// In en, this message translates to:
  /// **'Enter height in cm'**
  String get enterHeight;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight (KG)'**
  String get weight;

  /// No description provided for @enterWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter weight in kg'**
  String get enterWeight;

  /// No description provided for @bmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get bmi;

  /// No description provided for @enterBmi.
  ///
  /// In en, this message translates to:
  /// **'Enter BMI'**
  String get enterBmi;

  /// No description provided for @maritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital Status'**
  String get maritalStatus;

  /// No description provided for @married.
  ///
  /// In en, this message translates to:
  /// **'Married'**
  String get married;

  /// No description provided for @unmarried.
  ///
  /// In en, this message translates to:
  /// **'Unmarried'**
  String get unmarried;

  /// No description provided for @occupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get occupation;

  /// No description provided for @student.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get student;

  /// No description provided for @homeMaker.
  ///
  /// In en, this message translates to:
  /// **'Home Maker'**
  String get homeMaker;

  /// No description provided for @farmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmer;

  /// No description provided for @worker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get worker;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @salaried.
  ///
  /// In en, this message translates to:
  /// **'Salaried'**
  String get salaried;

  /// No description provided for @abhaId.
  ///
  /// In en, this message translates to:
  /// **'ABHA ID'**
  String get abhaId;

  /// No description provided for @enterAbhaId.
  ///
  /// In en, this message translates to:
  /// **'Enter ABHA ID'**
  String get enterAbhaId;

  /// No description provided for @idProof.
  ///
  /// In en, this message translates to:
  /// **'ID Proof'**
  String get idProof;

  /// No description provided for @adhar.
  ///
  /// In en, this message translates to:
  /// **'Aadhar Number'**
  String get adhar;

  /// No description provided for @voterCard.
  ///
  /// In en, this message translates to:
  /// **'Voter Card'**
  String get voterCard;

  /// No description provided for @drivingLicence.
  ///
  /// In en, this message translates to:
  /// **'Driving Licence'**
  String get drivingLicence;

  /// No description provided for @panCard.
  ///
  /// In en, this message translates to:
  /// **'Pan Card'**
  String get panCard;

  /// No description provided for @passport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get passport;

  /// No description provided for @rationCard.
  ///
  /// In en, this message translates to:
  /// **'Ration Card'**
  String get rationCard;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block / Tahsil'**
  String get block;

  /// No description provided for @enterBlock.
  ///
  /// In en, this message translates to:
  /// **'Enter Block / Tahsil'**
  String get enterBlock;

  /// No description provided for @village.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get village;

  /// No description provided for @enterVillage.
  ///
  /// In en, this message translates to:
  /// **'Enter Village'**
  String get enterVillage;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pin;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get enterPin;

  /// No description provided for @drug.
  ///
  /// In en, this message translates to:
  /// **'Drug'**
  String get drug;

  /// No description provided for @drugName.
  ///
  /// In en, this message translates to:
  /// **'Drug Name'**
  String get drugName;

  /// No description provided for @hintInstruction.
  ///
  /// In en, this message translates to:
  /// **'e.g. Take before food'**
  String get hintInstruction;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'No. of Days'**
  String get days;

  /// No description provided for @instruction.
  ///
  /// In en, this message translates to:
  /// **'Drug Instruction'**
  String get instruction;

  /// No description provided for @enterDrug.
  ///
  /// In en, this message translates to:
  /// **'Enter Drug Name'**
  String get enterDrug;

  /// No description provided for @enterInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter Drug Instruction'**
  String get enterInstruction;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'ADD NEW'**
  String get addNew;

  /// No description provided for @selectFrequency.
  ///
  /// In en, this message translates to:
  /// **'Select Frequency'**
  String get selectFrequency;

  /// No description provided for @dispensedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Dispensed Quantity'**
  String get dispensedQuantity;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @isPlannedVillage.
  ///
  /// In en, this message translates to:
  /// **'Is this planned village?'**
  String get isPlannedVillage;

  /// No description provided for @currentlyRegisteredAnc.
  ///
  /// In en, this message translates to:
  /// **'Currently registered ANC in village.'**
  String get currentlyRegisteredAnc;

  /// No description provided for @anmName.
  ///
  /// In en, this message translates to:
  /// **'Name of ANM'**
  String get anmName;

  /// No description provided for @anmContact.
  ///
  /// In en, this message translates to:
  /// **'Contact of ANM'**
  String get anmContact;

  /// No description provided for @ashaName.
  ///
  /// In en, this message translates to:
  /// **'Name of Asha worker'**
  String get ashaName;

  /// No description provided for @ashaContact.
  ///
  /// In en, this message translates to:
  /// **'Contact of Asha worker'**
  String get ashaContact;

  /// No description provided for @sarpanchName.
  ///
  /// In en, this message translates to:
  /// **'Name of Sarpanch'**
  String get sarpanchName;

  /// No description provided for @sarpanchContact.
  ///
  /// In en, this message translates to:
  /// **'Contact of Sarpanch'**
  String get sarpanchContact;

  /// No description provided for @mukhiyaName.
  ///
  /// In en, this message translates to:
  /// **'Name of Mukhiya'**
  String get mukhiyaName;

  /// No description provided for @mukhiyaContact.
  ///
  /// In en, this message translates to:
  /// **'Contact of Mukhiya'**
  String get mukhiyaContact;

  /// No description provided for @dispense.
  ///
  /// In en, this message translates to:
  /// **'Dispense'**
  String get dispense;

  /// No description provided for @advocacy.
  ///
  /// In en, this message translates to:
  /// **'Advocacy'**
  String get advocacy;

  /// No description provided for @indents.
  ///
  /// In en, this message translates to:
  /// **'Indents'**
  String get indents;

  /// No description provided for @staffAttendance.
  ///
  /// In en, this message translates to:
  /// **'Staff Attendance'**
  String get staffAttendance;

  /// No description provided for @selectDistrict.
  ///
  /// In en, this message translates to:
  /// **'Please select district'**
  String get selectDistrict;

  /// No description provided for @selectState.
  ///
  /// In en, this message translates to:
  /// **'Please select state'**
  String get selectState;

  /// No description provided for @selectIdProof.
  ///
  /// In en, this message translates to:
  /// **'Please select ID proof'**
  String get selectIdProof;

  /// No description provided for @selectOccupation.
  ///
  /// In en, this message translates to:
  /// **'Please select occupation'**
  String get selectOccupation;

  /// No description provided for @selectMaritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Please select marital status'**
  String get selectMaritalStatus;

  /// No description provided for @selectGender.
  ///
  /// In en, this message translates to:
  /// **'Please select gender'**
  String get selectGender;

  /// No description provided for @enterValidMobileNo.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid mobile number'**
  String get enterValidMobileNo;

  /// No description provided for @masterPleaseFillAllMandatoryFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all mandatory fields'**
  String get masterPleaseFillAllMandatoryFields;

  /// No description provided for @enterCvs.
  ///
  /// In en, this message translates to:
  /// **'Please enter CVS'**
  String get enterCvs;

  /// No description provided for @enterCns.
  ///
  /// In en, this message translates to:
  /// **'Please enter CNS'**
  String get enterCns;

  /// No description provided for @enterPa.
  ///
  /// In en, this message translates to:
  /// **'Please enter P/A'**
  String get enterPa;

  /// No description provided for @enterVision.
  ///
  /// In en, this message translates to:
  /// **'Please enter Vision'**
  String get enterVision;

  /// No description provided for @enterColourVision.
  ///
  /// In en, this message translates to:
  /// **'Please enter Colour Vision'**
  String get enterColourVision;

  /// No description provided for @enterCataract.
  ///
  /// In en, this message translates to:
  /// **'Please enter Cataract'**
  String get enterCataract;

  /// No description provided for @enterRs.
  ///
  /// In en, this message translates to:
  /// **'Please enter RS'**
  String get enterRs;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @enterNotes.
  ///
  /// In en, this message translates to:
  /// **'Please enter notes'**
  String get enterNotes;

  /// No description provided for @diagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get diagnosis;

  /// No description provided for @enterDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Please enter diagnosis'**
  String get enterDiagnosis;

  /// No description provided for @adviceTests.
  ///
  /// In en, this message translates to:
  /// **'Advice Tests'**
  String get adviceTests;

  /// No description provided for @enterAdviceTests.
  ///
  /// In en, this message translates to:
  /// **'Please enter advice tests'**
  String get enterAdviceTests;

  /// No description provided for @pastHistory.
  ///
  /// In en, this message translates to:
  /// **'Past History'**
  String get pastHistory;

  /// No description provided for @enterPastHistory.
  ///
  /// In en, this message translates to:
  /// **'Please enter past history'**
  String get enterPastHistory;

  /// No description provided for @dental.
  ///
  /// In en, this message translates to:
  /// **'Dental'**
  String get dental;

  /// No description provided for @enterDental.
  ///
  /// In en, this message translates to:
  /// **'Please select dental status'**
  String get enterDental;

  /// No description provided for @counsellingFamilyPlanning.
  ///
  /// In en, this message translates to:
  /// **'Counselling done on family planning'**
  String get counsellingFamilyPlanning;

  /// No description provided for @enterCounsellingFamilyPlanning.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Counselling done on family planning'**
  String get enterCounsellingFamilyPlanning;

  /// No description provided for @contraceptiveDistribution.
  ///
  /// In en, this message translates to:
  /// **'Contraceptive Distribution'**
  String get contraceptiveDistribution;

  /// No description provided for @enterContraceptiveDistribution.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Contraceptive Distribution'**
  String get enterContraceptiveDistribution;

  /// No description provided for @additionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional Notes (If any)'**
  String get additionalNotes;

  /// No description provided for @enterAdditionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Please enter additional notes'**
  String get enterAdditionalNotes;

  /// No description provided for @acuteIllness.
  ///
  /// In en, this message translates to:
  /// **'Acute illness'**
  String get acuteIllness;

  /// No description provided for @enterAcuteIllness.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Acute illness'**
  String get enterAcuteIllness;

  /// No description provided for @provisionalDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Provisional Diagnosis'**
  String get provisionalDiagnosis;

  /// No description provided for @enterProvisionalDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Please enter provisional diagnosis'**
  String get enterProvisionalDiagnosis;

  /// No description provided for @investigationRequired.
  ///
  /// In en, this message translates to:
  /// **'Investigation Required'**
  String get investigationRequired;

  /// No description provided for @enterInvestigationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter investigation required'**
  String get enterInvestigationRequired;

  /// No description provided for @treatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get treatment;

  /// No description provided for @enterTreatment.
  ///
  /// In en, this message translates to:
  /// **'Please enter treatment'**
  String get enterTreatment;

  /// No description provided for @referToHigherCenter.
  ///
  /// In en, this message translates to:
  /// **'Refer to higher center'**
  String get referToHigherCenter;

  /// No description provided for @enterReferToHigherCenter.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Refer to higher center'**
  String get enterReferToHigherCenter;

  /// No description provided for @confirmationForm.
  ///
  /// In en, this message translates to:
  /// **'Confirmation Form'**
  String get confirmationForm;

  /// No description provided for @mmuDoctorsName.
  ///
  /// In en, this message translates to:
  /// **'MMU Doctor\'s Name'**
  String get mmuDoctorsName;

  /// No description provided for @enterMmuDoctorsName.
  ///
  /// In en, this message translates to:
  /// **'Please enter MMU Doctor\'s Name'**
  String get enterMmuDoctorsName;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @enterPlace.
  ///
  /// In en, this message translates to:
  /// **'Please enter place'**
  String get enterPlace;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @patientType.
  ///
  /// In en, this message translates to:
  /// **'Patient Type'**
  String get patientType;

  /// No description provided for @enterPatientType.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Patient Type'**
  String get enterPatientType;

  /// No description provided for @nurseNotes.
  ///
  /// In en, this message translates to:
  /// **'Nurse notes'**
  String get nurseNotes;

  /// No description provided for @numberOfDays.
  ///
  /// In en, this message translates to:
  /// **'Number of Days'**
  String get numberOfDays;

  /// No description provided for @pleaseEnterDispensedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Please enter dispensed quantity'**
  String get pleaseEnterDispensedQuantity;

  /// No description provided for @formPreview.
  ///
  /// In en, this message translates to:
  /// **'Form Preview'**
  String get formPreview;

  /// No description provided for @ageValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for age'**
  String get ageValidation;

  /// No description provided for @smoke.
  ///
  /// In en, this message translates to:
  /// **'Do you smoke ? Smokeless product  Gutkha/Khaini'**
  String get smoke;

  /// No description provided for @smokeValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for smoke'**
  String get smokeValidation;

  /// No description provided for @alcohol.
  ///
  /// In en, this message translates to:
  /// **'Do you consume alcohol?'**
  String get alcohol;

  /// No description provided for @alcoholValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for alcohol'**
  String get alcoholValidation;

  /// No description provided for @waist.
  ///
  /// In en, this message translates to:
  /// **'Measurement of waist in (CM)'**
  String get waist;

  /// No description provided for @waistValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for waist in cm'**
  String get waistValidation;

  /// No description provided for @physicalActivity.
  ///
  /// In en, this message translates to:
  /// **'Physical activity for minimum 150 min in a week'**
  String get physicalActivity;

  /// No description provided for @physicalActivityValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Physical activity time'**
  String get physicalActivityValidation;

  /// No description provided for @familyHistory.
  ///
  /// In en, this message translates to:
  /// **'Do you have a family history? (parents/siblings) Diabetes, hypertension, stroke, malignancy, tuberculosis, mental health'**
  String get familyHistory;

  /// No description provided for @familyHistoryValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for family history'**
  String get familyHistoryValidation;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get never;

  /// No description provided for @intermittent.
  ///
  /// In en, this message translates to:
  /// **'Intermittent'**
  String get intermittent;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @lessThan90.
  ///
  /// In en, this message translates to:
  /// **'Less than 90 cm'**
  String get lessThan90;

  /// No description provided for @between90And100.
  ///
  /// In en, this message translates to:
  /// **'90–100 cm'**
  String get between90And100;

  /// No description provided for @greaterThan100.
  ///
  /// In en, this message translates to:
  /// **'Greater than 100 cm'**
  String get greaterThan100;

  /// No description provided for @noActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity'**
  String get noActivity;

  /// No description provided for @atLeast150.
  ///
  /// In en, this message translates to:
  /// **'At least 150 min/week'**
  String get atLeast150;

  /// No description provided for @lessThan150.
  ///
  /// In en, this message translates to:
  /// **'Less than 150 min/week'**
  String get lessThan150;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @below30.
  ///
  /// In en, this message translates to:
  /// **'Below 30 years'**
  String get below30;

  /// No description provided for @age30to39.
  ///
  /// In en, this message translates to:
  /// **'30–39 years'**
  String get age30to39;

  /// No description provided for @age40to49.
  ///
  /// In en, this message translates to:
  /// **'40–49 years'**
  String get age40to49;

  /// No description provided for @above50.
  ///
  /// In en, this message translates to:
  /// **'Above 50 years'**
  String get above50;

  /// No description provided for @shortnessOfBreath.
  ///
  /// In en, this message translates to:
  /// **'Shortness of breath?'**
  String get shortnessOfBreath;

  /// No description provided for @coughing.
  ///
  /// In en, this message translates to:
  /// **'Coughing more than 2 weeks, Blood in sputum?'**
  String get coughing;

  /// No description provided for @fever.
  ///
  /// In en, this message translates to:
  /// **'Fever more than two weeks'**
  String get fever;

  /// No description provided for @difficultyOpeningMouth.
  ///
  /// In en, this message translates to:
  /// **'Difficulty while opening mouth?'**
  String get difficultyOpeningMouth;

  /// No description provided for @ulcerPatch.
  ///
  /// In en, this message translates to:
  /// **'Ulcer/red/white patch/Growth in Mouth that has not healed in two weeks'**
  String get ulcerPatch;

  /// No description provided for @changeInVoice.
  ///
  /// In en, this message translates to:
  /// **'Any change in voice'**
  String get changeInVoice;

  /// No description provided for @difficultySwallowing.
  ///
  /// In en, this message translates to:
  /// **'Difficulty in swallowing?'**
  String get difficultySwallowing;

  /// No description provided for @burningSensation.
  ///
  /// In en, this message translates to:
  /// **'Burning sensation in mouth?'**
  String get burningSensation;

  /// No description provided for @weightLoss.
  ///
  /// In en, this message translates to:
  /// **'Unexpected Weight loss & Appetite'**
  String get weightLoss;

  /// No description provided for @bowelChange.
  ///
  /// In en, this message translates to:
  /// **'Change in bowel / Bladder habit'**
  String get bowelChange;

  /// No description provided for @bleeding.
  ///
  /// In en, this message translates to:
  /// **'Bleeding from any site of body'**
  String get bleeding;

  /// No description provided for @typhoid.
  ///
  /// In en, this message translates to:
  /// **'Typhoid'**
  String get typhoid;

  /// No description provided for @malaria.
  ///
  /// In en, this message translates to:
  /// **'Malaria'**
  String get malaria;

  /// No description provided for @tbTest.
  ///
  /// In en, this message translates to:
  /// **'TB test if required'**
  String get tbTest;

  /// No description provided for @tb.
  ///
  /// In en, this message translates to:
  /// **'TB'**
  String get tb;

  /// No description provided for @covid.
  ///
  /// In en, this message translates to:
  /// **'COVID'**
  String get covid;

  /// No description provided for @shortnessOfBreathValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Shortness of breath'**
  String get shortnessOfBreathValidation;

  /// No description provided for @coughingValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Coughing'**
  String get coughingValidation;

  /// No description provided for @feverValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Fever'**
  String get feverValidation;

  /// No description provided for @difficultyOpeningMouthValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Difficulty while opening mouth'**
  String get difficultyOpeningMouthValidation;

  /// No description provided for @ulcerPatchValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for symptoms'**
  String get ulcerPatchValidation;

  /// No description provided for @changeInVoiceValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for change in voice'**
  String get changeInVoiceValidation;

  /// No description provided for @difficultySwallowingValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Difficulty in swallowing'**
  String get difficultySwallowingValidation;

  /// No description provided for @burningSensationValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Burning sensation in mouth'**
  String get burningSensationValidation;

  /// No description provided for @weightLossValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Unexpected Weight loss & Appetite'**
  String get weightLossValidation;

  /// No description provided for @bowelChangeValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for symptoms'**
  String get bowelChangeValidation;

  /// No description provided for @bleedingValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for symptoms'**
  String get bleedingValidation;

  /// No description provided for @typhoidValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Typhoid'**
  String get typhoidValidation;

  /// No description provided for @malariaValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Malaria'**
  String get malariaValidation;

  /// No description provided for @tbTestValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for symptoms'**
  String get tbTestValidation;

  /// No description provided for @tbValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for TB'**
  String get tbValidation;

  /// No description provided for @covidValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select option for COVID'**
  String get covidValidation;

  /// No description provided for @askSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Ask if individuals have any of these symptoms'**
  String get askSymptoms;

  /// No description provided for @positive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get positive;

  /// No description provided for @negative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get negative;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @na.
  ///
  /// In en, this message translates to:
  /// **'NA'**
  String get na;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @oralExamNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get oralExamNormal;

  /// No description provided for @oralExamAbnormal.
  ///
  /// In en, this message translates to:
  /// **'Abnormal'**
  String get oralExamAbnormal;

  /// No description provided for @oralExamSelectDisease.
  ///
  /// In en, this message translates to:
  /// **'Select Disease'**
  String get oralExamSelectDisease;

  /// No description provided for @oralExamDiseaseLeukoplakia.
  ///
  /// In en, this message translates to:
  /// **'Leukoplakia'**
  String get oralExamDiseaseLeukoplakia;

  /// No description provided for @oralExamDiseaseOralCancer.
  ///
  /// In en, this message translates to:
  /// **'Oral Cancer'**
  String get oralExamDiseaseOralCancer;

  /// No description provided for @oralExamDiseaseLichenPlanus.
  ///
  /// In en, this message translates to:
  /// **'Lichen Planus'**
  String get oralExamDiseaseLichenPlanus;

  /// No description provided for @oralExamDiseaseCandidiasis.
  ///
  /// In en, this message translates to:
  /// **'Candidiasis'**
  String get oralExamDiseaseCandidiasis;

  /// No description provided for @oralExamDiseaseGingivitis.
  ///
  /// In en, this message translates to:
  /// **'Gingivitis'**
  String get oralExamDiseaseGingivitis;

  /// No description provided for @oralExamDiseaseOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get oralExamDiseaseOthers;

  /// No description provided for @oralExamLesionLocation.
  ///
  /// In en, this message translates to:
  /// **'Lesion Location *'**
  String get oralExamLesionLocation;

  /// No description provided for @oralExamSelectLesionLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Lesion Location'**
  String get oralExamSelectLesionLocation;

  /// No description provided for @oralExamLocationTongue.
  ///
  /// In en, this message translates to:
  /// **'Tongue'**
  String get oralExamLocationTongue;

  /// No description provided for @oralExamLocationBuccalMucosa.
  ///
  /// In en, this message translates to:
  /// **'Buccal Mucosa'**
  String get oralExamLocationBuccalMucosa;

  /// No description provided for @oralExamLocationPalate.
  ///
  /// In en, this message translates to:
  /// **'Palate'**
  String get oralExamLocationPalate;

  /// No description provided for @oralExamLocationLip.
  ///
  /// In en, this message translates to:
  /// **'Lip'**
  String get oralExamLocationLip;

  /// No description provided for @oralExamLocationGum.
  ///
  /// In en, this message translates to:
  /// **'Gum'**
  String get oralExamLocationGum;

  /// No description provided for @oralExamSelectSide.
  ///
  /// In en, this message translates to:
  /// **'Select Side'**
  String get oralExamSelectSide;

  /// No description provided for @oralExamSideLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get oralExamSideLeft;

  /// No description provided for @oralExamSideRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get oralExamSideRight;

  /// No description provided for @oralExamSideNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get oralExamSideNone;

  /// No description provided for @oralExamSizeCm.
  ///
  /// In en, this message translates to:
  /// **'Size (CM)'**
  String get oralExamSizeCm;

  /// No description provided for @oralExamSizeHint.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get oralExamSizeHint;

  /// No description provided for @oralExamAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add New'**
  String get oralExamAddNew;

  /// No description provided for @oralExamFillAllBeforeAdd.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields before adding new section.'**
  String get oralExamFillAllBeforeAdd;

  /// No description provided for @oralExamFillAllBeforeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Please fill all lesion details before submitting'**
  String get oralExamFillAllBeforeSubmit;

  /// No description provided for @riskAssessment.
  ///
  /// In en, this message translates to:
  /// **'RISK ASSESSMENT'**
  String get riskAssessment;

  /// No description provided for @partBForm.
  ///
  /// In en, this message translates to:
  /// **'PART B FORM'**
  String get partBForm;

  /// No description provided for @oralExamination.
  ///
  /// In en, this message translates to:
  /// **'ORAL EXAMINATION'**
  String get oralExamination;

  /// No description provided for @pastHistoryAnc.
  ///
  /// In en, this message translates to:
  /// **'PAST HISTORY'**
  String get pastHistoryAnc;

  /// No description provided for @ancHistory.
  ///
  /// In en, this message translates to:
  /// **'ANC HISTORY'**
  String get ancHistory;

  /// No description provided for @investigations.
  ///
  /// In en, this message translates to:
  /// **'INVESTIGATIONS'**
  String get investigations;

  /// No description provided for @findingsForm.
  ///
  /// In en, this message translates to:
  /// **'FINDINGS FORM'**
  String get findingsForm;

  /// No description provided for @confirmationFormAnc.
  ///
  /// In en, this message translates to:
  /// **'CONFIRMATION FORM'**
  String get confirmationFormAnc;

  /// No description provided for @enterDate.
  ///
  /// In en, this message translates to:
  /// **'Enter Date'**
  String get enterDate;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @patientWise.
  ///
  /// In en, this message translates to:
  /// **'Patient wise'**
  String get patientWise;

  /// No description provided for @unitWise.
  ///
  /// In en, this message translates to:
  /// **'Unit wise'**
  String get unitWise;

  /// No description provided for @consumable.
  ///
  /// In en, this message translates to:
  /// **'Consumable'**
  String get consumable;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @online_mode.
  ///
  /// In en, this message translates to:
  /// **'Online Mode'**
  String get online_mode;

  /// No description provided for @real_time.
  ///
  /// In en, this message translates to:
  /// **'Real Time'**
  String get real_time;

  /// No description provided for @hotspot.
  ///
  /// In en, this message translates to:
  /// **'Hotspot'**
  String get hotspot;

  /// No description provided for @dialog_sync_title.
  ///
  /// In en, this message translates to:
  /// **'Do you want to change data sync mode?'**
  String get dialog_sync_title;

  /// No description provided for @indentType.
  ///
  /// In en, this message translates to:
  /// **'Indent Type'**
  String get indentType;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemName;

  /// No description provided for @createdDate.
  ///
  /// In en, this message translates to:
  /// **'Created Date'**
  String get createdDate;

  /// No description provided for @totalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total Quantity'**
  String get totalQuantity;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @remark.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get remark;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @pleaseEnterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Please enter quantity'**
  String get pleaseEnterQuantity;

  /// No description provided for @quantityGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than 0'**
  String get quantityGreaterThanZero;

  /// No description provided for @quantityExceedTotal.
  ///
  /// In en, this message translates to:
  /// **'Quantity cannot exceed total quantity'**
  String get quantityExceedTotal;

  /// No description provided for @remarkRequired.
  ///
  /// In en, this message translates to:
  /// **'Remark is required'**
  String get remarkRequired;

  /// No description provided for @formSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Form submitted successfully'**
  String get formSubmitted;

  /// No description provided for @tprNote.
  ///
  /// In en, this message translates to:
  /// **'*T/P/R(Qt) : Total/Pending/Received Quantity'**
  String get tprNote;

  /// No description provided for @statusNote.
  ///
  /// In en, this message translates to:
  /// **'*St. : Status'**
  String get statusNote;

  /// No description provided for @legendRejected.
  ///
  /// In en, this message translates to:
  /// **': Rejected'**
  String get legendRejected;

  /// No description provided for @legendPartiallyApproved.
  ///
  /// In en, this message translates to:
  /// **': Partially Approved'**
  String get legendPartiallyApproved;

  /// No description provided for @legendInRequest.
  ///
  /// In en, this message translates to:
  /// **': In request'**
  String get legendInRequest;

  /// No description provided for @legendFullyApproved.
  ///
  /// In en, this message translates to:
  /// **': Fully approved'**
  String get legendFullyApproved;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @tpr.
  ///
  /// In en, this message translates to:
  /// **'T/P/R(Qt)'**
  String get tpr;

  /// No description provided for @reqDate.
  ///
  /// In en, this message translates to:
  /// **'Req.Date'**
  String get reqDate;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'St.'**
  String get status;

  /// No description provided for @indentRequestForm.
  ///
  /// In en, this message translates to:
  /// **'Indent Request Form'**
  String get indentRequestForm;

  /// No description provided for @expectedDate.
  ///
  /// In en, this message translates to:
  /// **'Expected Date'**
  String get expectedDate;

  /// No description provided for @intendRequest.
  ///
  /// In en, this message translates to:
  /// **'Indent Request'**
  String get intendRequest;

  /// No description provided for @intendRequestList.
  ///
  /// In en, this message translates to:
  /// **'Indent Request List'**
  String get intendRequestList;

  /// No description provided for @enterTb.
  ///
  /// In en, this message translates to:
  /// **'Enter TB'**
  String get enterTb;

  /// No description provided for @htn.
  ///
  /// In en, this message translates to:
  /// **'HTN'**
  String get htn;

  /// No description provided for @enterHtn.
  ///
  /// In en, this message translates to:
  /// **'Enter HTN'**
  String get enterHtn;

  /// No description provided for @cardiacDisease.
  ///
  /// In en, this message translates to:
  /// **'Cardiac Disease'**
  String get cardiacDisease;

  /// No description provided for @enterCardiacDisease.
  ///
  /// In en, this message translates to:
  /// **'Enter Cardiac Disease'**
  String get enterCardiacDisease;

  /// No description provided for @dm.
  ///
  /// In en, this message translates to:
  /// **'DM'**
  String get dm;

  /// No description provided for @enterDm.
  ///
  /// In en, this message translates to:
  /// **'Enter DM'**
  String get enterDm;

  /// No description provided for @asthma.
  ///
  /// In en, this message translates to:
  /// **'Asthma'**
  String get asthma;

  /// No description provided for @enterAsthma.
  ///
  /// In en, this message translates to:
  /// **'Enter Asthma'**
  String get enterAsthma;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get others;

  /// No description provided for @enterOthers.
  ///
  /// In en, this message translates to:
  /// **'Enter Others'**
  String get enterOthers;

  /// No description provided for @lmp.
  ///
  /// In en, this message translates to:
  /// **'LMP'**
  String get lmp;

  /// No description provided for @enterLmp.
  ///
  /// In en, this message translates to:
  /// **'Enter LMP'**
  String get enterLmp;

  /// No description provided for @upt.
  ///
  /// In en, this message translates to:
  /// **'UPT'**
  String get upt;

  /// No description provided for @selectUpt.
  ///
  /// In en, this message translates to:
  /// **'Select option for UPT'**
  String get selectUpt;

  /// No description provided for @trimester.
  ///
  /// In en, this message translates to:
  /// **'Trimester'**
  String get trimester;

  /// No description provided for @selectTrimester.
  ///
  /// In en, this message translates to:
  /// **'Select option for Trimester'**
  String get selectTrimester;

  /// No description provided for @obsHistory.
  ///
  /// In en, this message translates to:
  /// **'Obs History:'**
  String get obsHistory;

  /// No description provided for @g.
  ///
  /// In en, this message translates to:
  /// **'G'**
  String get g;

  /// No description provided for @enterG.
  ///
  /// In en, this message translates to:
  /// **'Enter G'**
  String get enterG;

  /// No description provided for @p.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get p;

  /// No description provided for @enterP.
  ///
  /// In en, this message translates to:
  /// **'Enter P'**
  String get enterP;

  /// No description provided for @l.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get l;

  /// No description provided for @enterL.
  ///
  /// In en, this message translates to:
  /// **'Enter L'**
  String get enterL;

  /// No description provided for @a.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get a;

  /// No description provided for @enterA.
  ///
  /// In en, this message translates to:
  /// **'Enter A'**
  String get enterA;

  /// No description provided for @previousObsHistory.
  ///
  /// In en, this message translates to:
  /// **'Previous Obs History:'**
  String get previousObsHistory;

  /// No description provided for @aph.
  ///
  /// In en, this message translates to:
  /// **'APH'**
  String get aph;

  /// No description provided for @enterAph.
  ///
  /// In en, this message translates to:
  /// **'Enter APH'**
  String get enterAph;

  /// No description provided for @eclampsia.
  ///
  /// In en, this message translates to:
  /// **'Eclampsia'**
  String get eclampsia;

  /// No description provided for @enterEclampsia.
  ///
  /// In en, this message translates to:
  /// **'Enter Eclampsia'**
  String get enterEclampsia;

  /// No description provided for @pih.
  ///
  /// In en, this message translates to:
  /// **'PIH'**
  String get pih;

  /// No description provided for @enterPih.
  ///
  /// In en, this message translates to:
  /// **'Enter PIH'**
  String get enterPih;

  /// No description provided for @pph.
  ///
  /// In en, this message translates to:
  /// **'PPH'**
  String get pph;

  /// No description provided for @enterPph.
  ///
  /// In en, this message translates to:
  /// **'Enter PPH'**
  String get enterPph;

  /// No description provided for @anemia.
  ///
  /// In en, this message translates to:
  /// **'Anemia'**
  String get anemia;

  /// No description provided for @enterAnemia.
  ///
  /// In en, this message translates to:
  /// **'Enter Anemia'**
  String get enterAnemia;

  /// No description provided for @delayedLabour.
  ///
  /// In en, this message translates to:
  /// **'Delayed labour'**
  String get delayedLabour;

  /// No description provided for @enterDelayedLabour.
  ///
  /// In en, this message translates to:
  /// **'Enter Delayed labour'**
  String get enterDelayedLabour;

  /// No description provided for @lscs.
  ///
  /// In en, this message translates to:
  /// **'LSCS'**
  String get lscs;

  /// No description provided for @enterLscs.
  ///
  /// In en, this message translates to:
  /// **'Enter LSCS'**
  String get enterLscs;

  /// No description provided for @pleaseFillMandatoryFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all mandatory fields'**
  String get pleaseFillMandatoryFields;

  /// No description provided for @ancVisitForm.
  ///
  /// In en, this message translates to:
  /// **'ANC Visit Form {index}'**
  String ancVisitForm(Object index);

  /// No description provided for @gestationalAge.
  ///
  /// In en, this message translates to:
  /// **'Gestational Age'**
  String get gestationalAge;

  /// No description provided for @enterGestationalAge.
  ///
  /// In en, this message translates to:
  /// **'Enter Gestational Age'**
  String get enterGestationalAge;

  /// No description provided for @bp.
  ///
  /// In en, this message translates to:
  /// **'BP'**
  String get bp;

  /// No description provided for @enterBp.
  ///
  /// In en, this message translates to:
  /// **'Enter BP'**
  String get enterBp;

  /// No description provided for @pallorIcterus.
  ///
  /// In en, this message translates to:
  /// **'Pallor/Icterus'**
  String get pallorIcterus;

  /// No description provided for @enterDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter details'**
  String get enterDetails;

  /// No description provided for @pedalOedema.
  ///
  /// In en, this message translates to:
  /// **'Pedal Oedema'**
  String get pedalOedema;

  /// No description provided for @injectionTt.
  ///
  /// In en, this message translates to:
  /// **'Injection TT'**
  String get injectionTt;

  /// No description provided for @heightOfUterus.
  ///
  /// In en, this message translates to:
  /// **'Height of Uterus'**
  String get heightOfUterus;

  /// No description provided for @enterHeightOfUterus.
  ///
  /// In en, this message translates to:
  /// **'Enter Height of Uterus'**
  String get enterHeightOfUterus;

  /// No description provided for @fetalLie.
  ///
  /// In en, this message translates to:
  /// **'Fetal Lie'**
  String get fetalLie;

  /// No description provided for @enterFetalLie.
  ///
  /// In en, this message translates to:
  /// **'Enter Fetal Lie'**
  String get enterFetalLie;

  /// No description provided for @fetalMovement.
  ///
  /// In en, this message translates to:
  /// **'Fetal Movement'**
  String get fetalMovement;

  /// No description provided for @enterFetalMovement.
  ///
  /// In en, this message translates to:
  /// **'Enter Fetal Movement'**
  String get enterFetalMovement;

  /// No description provided for @fhs.
  ///
  /// In en, this message translates to:
  /// **'FHS'**
  String get fhs;

  /// No description provided for @enterFhs.
  ///
  /// In en, this message translates to:
  /// **'Enter FHS'**
  String get enterFhs;

  /// No description provided for @pv.
  ///
  /// In en, this message translates to:
  /// **'PV'**
  String get pv;

  /// No description provided for @paForm.
  ///
  /// In en, this message translates to:
  /// **'P/A Form {index}'**
  String paForm(Object index);

  /// No description provided for @investigationForm.
  ///
  /// In en, this message translates to:
  /// **'Investigation Form{index}'**
  String investigationForm(Object index);

  /// No description provided for @hb.
  ///
  /// In en, this message translates to:
  /// **'Hb'**
  String get hb;

  /// No description provided for @enterHb.
  ///
  /// In en, this message translates to:
  /// **'Enter Hb'**
  String get enterHb;

  /// No description provided for @bsl.
  ///
  /// In en, this message translates to:
  /// **'BSL'**
  String get bsl;

  /// No description provided for @enterBsl.
  ///
  /// In en, this message translates to:
  /// **'Enter BSL'**
  String get enterBsl;

  /// No description provided for @urineAlbumin.
  ///
  /// In en, this message translates to:
  /// **'Urine Albumin'**
  String get urineAlbumin;

  /// No description provided for @enterUrineAlbumin.
  ///
  /// In en, this message translates to:
  /// **'Enter Urine Albumin'**
  String get enterUrineAlbumin;

  /// No description provided for @urineSugar.
  ///
  /// In en, this message translates to:
  /// **'Urine Sugar'**
  String get urineSugar;

  /// No description provided for @enterUrineSugar.
  ///
  /// In en, this message translates to:
  /// **'Enter Urine Sugar'**
  String get enterUrineSugar;

  /// No description provided for @hiv.
  ///
  /// In en, this message translates to:
  /// **'HIV'**
  String get hiv;

  /// No description provided for @selectHivStatus.
  ///
  /// In en, this message translates to:
  /// **'Select HIV Status'**
  String get selectHivStatus;

  /// No description provided for @enterHivStatus.
  ///
  /// In en, this message translates to:
  /// **'Select HIV status'**
  String get enterHivStatus;

  /// No description provided for @nonReactive.
  ///
  /// In en, this message translates to:
  /// **'Non-Reactive'**
  String get nonReactive;

  /// No description provided for @notReactive.
  ///
  /// In en, this message translates to:
  /// **'Not Reactive'**
  String get notReactive;

  /// No description provided for @hbsag.
  ///
  /// In en, this message translates to:
  /// **'HBsAg'**
  String get hbsag;

  /// No description provided for @selectHbsagStatus.
  ///
  /// In en, this message translates to:
  /// **'Select HBsAg Status'**
  String get selectHbsagStatus;

  /// No description provided for @enterHbsagStatus.
  ///
  /// In en, this message translates to:
  /// **'Select HBsAg status'**
  String get enterHbsagStatus;

  /// No description provided for @reactive.
  ///
  /// In en, this message translates to:
  /// **'Reactive'**
  String get reactive;

  /// No description provided for @notRequired.
  ///
  /// In en, this message translates to:
  /// **'Not Required'**
  String get notRequired;

  /// No description provided for @hcv.
  ///
  /// In en, this message translates to:
  /// **'HCV'**
  String get hcv;

  /// No description provided for @selectHcvStatus.
  ///
  /// In en, this message translates to:
  /// **'Select HCV Status'**
  String get selectHcvStatus;

  /// No description provided for @enterHcvStatus.
  ///
  /// In en, this message translates to:
  /// **'Select HCV status'**
  String get enterHcvStatus;

  /// No description provided for @syphilis.
  ///
  /// In en, this message translates to:
  /// **'Syphilis'**
  String get syphilis;

  /// No description provided for @selectSyphilisStatus.
  ///
  /// In en, this message translates to:
  /// **'Select Syphilis Status'**
  String get selectSyphilisStatus;

  /// No description provided for @enterSyphilisStatus.
  ///
  /// In en, this message translates to:
  /// **'Select Syphilis status'**
  String get enterSyphilisStatus;

  /// No description provided for @bloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood Group'**
  String get bloodGroup;

  /// No description provided for @enterBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Enter Blood Group'**
  String get enterBloodGroup;

  /// No description provided for @findings.
  ///
  /// In en, this message translates to:
  /// **'Findings'**
  String get findings;

  /// No description provided for @enterFindings.
  ///
  /// In en, this message translates to:
  /// **'Enter findings'**
  String get enterFindings;

  /// No description provided for @treatments.
  ///
  /// In en, this message translates to:
  /// **'Treatments'**
  String get treatments;

  /// No description provided for @enterTreatments.
  ///
  /// In en, this message translates to:
  /// **'Enter Treatments'**
  String get enterTreatments;

  /// No description provided for @pleaseSelectReferOption.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Refer to higher center'**
  String get pleaseSelectReferOption;

  /// No description provided for @alreadyDonePositive.
  ///
  /// In en, this message translates to:
  /// **'Already done and Positive'**
  String get alreadyDonePositive;

  /// No description provided for @doctorName.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s Name'**
  String get doctorName;

  /// No description provided for @enterDoctorName.
  ///
  /// In en, this message translates to:
  /// **'Enter Doctor\'s Name'**
  String get enterDoctorName;

  /// No description provided for @pleaseSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Please select date'**
  String get pleaseSelectDate;

  /// No description provided for @todaysVisits.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Visits'**
  String get todaysVisits;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'RESET'**
  String get reset;

  /// No description provided for @todaysAttendance.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Attendance'**
  String get todaysAttendance;

  /// No description provided for @leavesRequests.
  ///
  /// In en, this message translates to:
  /// **'Leaves Requests'**
  String get leavesRequests;

  /// No description provided for @leaveRequest.
  ///
  /// In en, this message translates to:
  /// **'LEAVE REQUEST'**
  String get leaveRequest;

  /// No description provided for @leaveDetails.
  ///
  /// In en, this message translates to:
  /// **'LEAVE DETAILS'**
  String get leaveDetails;

  /// No description provided for @selectStaff.
  ///
  /// In en, this message translates to:
  /// **'Select Staff'**
  String get selectStaff;

  /// No description provided for @leaveStartDate.
  ///
  /// In en, this message translates to:
  /// **'Leave Start Date'**
  String get leaveStartDate;

  /// No description provided for @leaveEndDate.
  ///
  /// In en, this message translates to:
  /// **'Leave End Date'**
  String get leaveEndDate;

  /// No description provided for @leaveType.
  ///
  /// In en, this message translates to:
  /// **'Leave Type'**
  String get leaveType;

  /// No description provided for @privilege.
  ///
  /// In en, this message translates to:
  /// **'Privilege'**
  String get privilege;

  /// No description provided for @medical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get medical;

  /// No description provided for @leaveReason.
  ///
  /// In en, this message translates to:
  /// **'Leave Reason'**
  String get leaveReason;

  /// No description provided for @leaveRequestSuccess.
  ///
  /// In en, this message translates to:
  /// **'Leave request submitted successfully!'**
  String get leaveRequestSuccess;

  /// No description provided for @fixValidationErrors.
  ///
  /// In en, this message translates to:
  /// **'Please fix the validation errors'**
  String get fixValidationErrors;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @enterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter First Name'**
  String get enterFirstName;

  /// No description provided for @masterPleaseEnterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Please enter first name'**
  String get masterPleaseEnterFirstName;

  /// No description provided for @middleName.
  ///
  /// In en, this message translates to:
  /// **'Middle Name'**
  String get middleName;

  /// No description provided for @enterMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Enter Middle Name'**
  String get enterMiddleName;

  /// No description provided for @masterPleaseEnterMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Please enter middle name'**
  String get masterPleaseEnterMiddleName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @enterLastName.
  ///
  /// In en, this message translates to:
  /// **'Enter Last Name'**
  String get enterLastName;

  /// No description provided for @masterPleaseEnterLastName.
  ///
  /// In en, this message translates to:
  /// **'Please enter last name'**
  String get masterPleaseEnterLastName;

  /// No description provided for @loginWithBiometric.
  ///
  /// In en, this message translates to:
  /// **'Login With Biometric'**
  String get loginWithBiometric;

  /// No description provided for @verifyPin.
  ///
  /// In en, this message translates to:
  /// **'Verify PIN'**
  String get verifyPin;

  /// No description provided for @enter4DigitPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your 4 digit PIN'**
  String get enter4DigitPin;

  /// No description provided for @setupNewPin.
  ///
  /// In en, this message translates to:
  /// **'SET-UP NEW PIN'**
  String get setupNewPin;

  /// No description provided for @enterNewPin.
  ///
  /// In en, this message translates to:
  /// **'Enter new PIN'**
  String get enterNewPin;

  /// No description provided for @reenterNewPin.
  ///
  /// In en, this message translates to:
  /// **'Re-enter new PIN'**
  String get reenterNewPin;

  /// No description provided for @pinInstruction.
  ///
  /// In en, this message translates to:
  /// **'PIN is a 4-digit PIN that you have to set for mandatory two-factor authentication'**
  String get pinInstruction;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPin;

  /// No description provided for @pinSuccessfullySet.
  ///
  /// In en, this message translates to:
  /// **'PIN successfully set'**
  String get pinSuccessfullySet;

  /// No description provided for @pinLengthError.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 4 digits long'**
  String get pinLengthError;

  /// No description provided for @pinMismatchError.
  ///
  /// In en, this message translates to:
  /// **'PIN and Re-entered PIN do not match'**
  String get pinMismatchError;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @prescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get prescription;

  /// No description provided for @save_patient_checkup.
  ///
  /// In en, this message translates to:
  /// **'Save Patient Checkup'**
  String get save_patient_checkup;

  /// No description provided for @menstrualHistory.
  ///
  /// In en, this message translates to:
  /// **'Menstrual History'**
  String get menstrualHistory;

  /// No description provided for @enterMenstrualHistory.
  ///
  /// In en, this message translates to:
  /// **'Enter Menstrual History'**
  String get enterMenstrualHistory;

  /// No description provided for @enterPreviousObsHistory.
  ///
  /// In en, this message translates to:
  /// **'Enter Previous Obs History'**
  String get enterPreviousObsHistory;

  /// No description provided for @enterObsHistory.
  ///
  /// In en, this message translates to:
  /// **'Enter Obs History'**
  String get enterObsHistory;

  /// No description provided for @stillBirthAbortionIUD.
  ///
  /// In en, this message translates to:
  /// **'Still Birth Abortion IUD'**
  String get stillBirthAbortionIUD;

  /// No description provided for @enterStillBirthAbortionIUD.
  ///
  /// In en, this message translates to:
  /// **'Enter Still Birth Abortion IUD'**
  String get enterStillBirthAbortionIUD;

  /// No description provided for @ifFeverRequiredTest.
  ///
  /// In en, this message translates to:
  /// **'If Fever (Required Test)?:'**
  String get ifFeverRequiredTest;

  /// No description provided for @referralCenter.
  ///
  /// In en, this message translates to:
  /// **'Referral Center'**
  String get referralCenter;

  /// No description provided for @referredFor.
  ///
  /// In en, this message translates to:
  /// **'Referred for'**
  String get referredFor;

  /// No description provided for @enterReferralCenter.
  ///
  /// In en, this message translates to:
  /// **'Please select option for Referral Center'**
  String get enterReferralCenter;

  /// No description provided for @selectReferredFor.
  ///
  /// In en, this message translates to:
  /// **'Select referred for'**
  String get selectReferredFor;

  /// No description provided for @plannedVillage.
  ///
  /// In en, this message translates to:
  /// **'Planned Village'**
  String get plannedVillage;

  /// No description provided for @bslRange.
  ///
  /// In en, this message translates to:
  /// **'BSL must be between 40 and 500'**
  String get bslRange;

  /// No description provided for @hbRange.
  ///
  /// In en, this message translates to:
  /// **'Hb must be between 3.0 and 20.0'**
  String get hbRange;

  /// No description provided for @otherspecify.
  ///
  /// In en, this message translates to:
  /// **'Other (please specify)'**
  String get otherspecify;

  /// No description provided for @birthAbortionIUD.
  ///
  /// In en, this message translates to:
  /// **'Still Birth Abortion IUD'**
  String get birthAbortionIUD;

  /// No description provided for @pleaseReferalCenter.
  ///
  /// In en, this message translates to:
  /// **'Please select referral center'**
  String get pleaseReferalCenter;

  /// No description provided for @pleasespecifyReferalCenter.
  ///
  /// In en, this message translates to:
  /// **'Please specify referral center'**
  String get pleasespecifyReferalCenter;

  /// No description provided for @lesion.
  ///
  /// In en, this message translates to:
  /// **'Lesion'**
  String get lesion;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @location1.
  ///
  /// In en, this message translates to:
  /// **'Location 1'**
  String get location1;

  /// No description provided for @location2.
  ///
  /// In en, this message translates to:
  /// **'Location 2'**
  String get location2;

  /// No description provided for @formOnlineSynced.
  ///
  /// In en, this message translates to:
  /// **'Form synced and saved locally!'**
  String get formOnlineSynced;

  /// No description provided for @formOfflineSynced.
  ///
  /// In en, this message translates to:
  /// **'Offline: form saved locally!'**
  String get formOfflineSynced;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed'**
  String get saveFailed;

  /// No description provided for @invalidDataFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid data format in form_json'**
  String get invalidDataFormat;

  /// No description provided for @noPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'No Prescription Data Available'**
  String get noPrescriptions;

  /// No description provided for @cbacSubmission.
  ///
  /// In en, this message translates to:
  /// **'CBAC Form details have been successfully submitted.'**
  String get cbacSubmission;

  /// No description provided for @formNotFilled.
  ///
  /// In en, this message translates to:
  /// **'Form Not Filled Yet'**
  String get formNotFilled;

  /// No description provided for @doctorDetailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Doctor visit details have been successfully submitted.'**
  String get doctorDetailsSaved;

  /// No description provided for @validTemp.
  ///
  /// In en, this message translates to:
  /// **'Enter valid temperature'**
  String get validTemp;

  /// No description provided for @rangeTemp.
  ///
  /// In en, this message translates to:
  /// **'Temperature must be between 90–106 °F'**
  String get rangeTemp;

  /// No description provided for @validSpO2.
  ///
  /// In en, this message translates to:
  /// **'Enter valid SpO₂'**
  String get validSpO2;

  /// No description provided for @rangeSpO2.
  ///
  /// In en, this message translates to:
  /// **'SpO₂ must be between 70–100 %'**
  String get rangeSpO2;

  /// No description provided for @validBSLR.
  ///
  /// In en, this message translates to:
  /// **'Enter valid BSL(R)'**
  String get validBSLR;

  /// No description provided for @bslrRange.
  ///
  /// In en, this message translates to:
  /// **'BSL(R) must be between 50–600 mg/dL'**
  String get bslrRange;

  /// No description provided for @validRaspiration.
  ///
  /// In en, this message translates to:
  /// **'Enter valid respiration rate'**
  String get validRaspiration;

  /// No description provided for @raspirationRange.
  ///
  /// In en, this message translates to:
  /// **'Respiration must be between 8–24 per min'**
  String get raspirationRange;

  /// No description provided for @validPulse.
  ///
  /// In en, this message translates to:
  /// **'Enter valid pulse'**
  String get validPulse;

  /// No description provided for @pulseRange.
  ///
  /// In en, this message translates to:
  /// **'Pulse must be between 50–240 bpm'**
  String get pulseRange;

  /// No description provided for @validDiastolicBp.
  ///
  /// In en, this message translates to:
  /// **'Enter valid diastolic BP'**
  String get validDiastolicBp;

  /// No description provided for @diastolicBpRange.
  ///
  /// In en, this message translates to:
  /// **'Diastolic BP must be between 50–130 mmHg'**
  String get diastolicBpRange;

  /// No description provided for @validSystolicBp.
  ///
  /// In en, this message translates to:
  /// **'Enter valid systolic BP'**
  String get validSystolicBp;

  /// No description provided for @systolicBpRange.
  ///
  /// In en, this message translates to:
  /// **'Systolic BP must be between 70–240 mmHg'**
  String get systolicBpRange;

  /// No description provided for @patientHistory.
  ///
  /// In en, this message translates to:
  /// **'Patient History'**
  String get patientHistory;

  /// No description provided for @patientVisit.
  ///
  /// In en, this message translates to:
  /// **'Patient Visits'**
  String get patientVisit;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No history found'**
  String get noHistory;

  /// No description provided for @disease.
  ///
  /// In en, this message translates to:
  /// **'disease'**
  String get disease;

  /// No description provided for @done_positive.
  ///
  /// In en, this message translates to:
  /// **'Already done and positive'**
  String get done_positive;

  /// No description provided for @patient_check_details.
  ///
  /// In en, this message translates to:
  /// **'Patient Checkup Details'**
  String get patient_check_details;

  /// No description provided for @pin_Validation.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 6 digits'**
  String get pin_Validation;

  /// No description provided for @savePharmacyForm.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy Form details have been successfully submitted.'**
  String get savePharmacyForm;

  /// No description provided for @selectStartDate.
  ///
  /// In en, this message translates to:
  /// **'Please select start date'**
  String get selectStartDate;

  /// No description provided for @selectEndDate.
  ///
  /// In en, this message translates to:
  /// **'Please select end date'**
  String get selectEndDate;

  /// No description provided for @validationEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date must be after start date'**
  String get validationEndDate;

  /// No description provided for @dateFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid date format'**
  String get dateFormat;

  /// No description provided for @enterLeaveReason.
  ///
  /// In en, this message translates to:
  /// **'Please enter leave reason'**
  String get enterLeaveReason;

  /// No description provided for @reasonValidation.
  ///
  /// In en, this message translates to:
  /// **'Reason must be at least 10 characters'**
  String get reasonValidation;

  /// No description provided for @imageNotFound.
  ///
  /// In en, this message translates to:
  /// **'छवि नहीं मिली'**
  String get imageNotFound;

  /// No description provided for @saveVillageData.
  ///
  /// In en, this message translates to:
  /// **'गांव की जानकारी सफलतापूर्वक जमा कर दी गई है।'**
  String get saveVillageData;

  /// No description provided for @plannedVillageName.
  ///
  /// In en, this message translates to:
  /// **'Planned Village Name'**
  String get plannedVillageName;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'hi': return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
