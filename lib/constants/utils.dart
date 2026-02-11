import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../Database/Database_helper.dart';
import '../Database/db_tables/db_tables.dart';
import '../presentation/home_screen/home.dart';
import '../presentation/patient_registration/controller/patient_registration_controller.dart';
import '../presentation/patient_registration/model/device_app_info.dart';
import '../presentation/patient_registration/model/patientDetails.dart';
import 'Theme.dart';


class Utils {

  static void navigateToHome(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) =>HomeScreen(showWelcome: true),
      ),
    );
  }

  static Widget buildLabeledDropdown<T>({
    required String label,
    IconData? labelIcon,
    ImageProvider? labelImage,
    required List<DropdownMenuItem<T>> items,
    T? value,
    String? hintText,
    void Function(T?)? onChanged,
    String? Function(T?)? validator,
    bool showAsterisk = false, // 👈 new param
  }) {
    // 👇 convert empty string values into null so dropdown shows hint
    final T? effectiveValue = (value is String && value.trim().isEmpty) ? null : value;

    return DropdownButtonFormField<T>(
      value: effectiveValue,
      items: items,
      onChanged: onChanged,
      validator: validator,
      icon: const Icon(Icons.arrow_drop_down, color: Colors.blueGrey),
      decoration: InputDecoration(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (labelIcon != null) ...[
              Icon(labelIcon, size: 18, color: Colors.blueGrey),
              const SizedBox(width: 6),
            ] else if (labelImage != null) ...[
              Image(
                image: labelImage,
                width: 18,
                height: 18,
                color: Colors.blueGrey,
                colorBlendMode: BlendMode.srcIn,
              ),
              const SizedBox(width: 6),
            ],
            RichText(
              text: TextSpan(
                text: label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.black87,
                ),
                children: showAsterisk
                    ? const [
                  TextSpan(
                    text: " *",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ]
                    : [],
              ),
            ),
          ],
        ),
        hintText: hintText,
        contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
        border: InputBorder.none,
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue.shade400, width: 1.5),
        ),
      ),
    );
  }


  static Widget buildLabeledTextField({
    required String label,
    IconData? labelIcon,
    ImageProvider? labelImage,
    String? hintText,
    TextEditingController? controller,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    int? maxLines,
    bool showAsterisk = false,
    bool readOnly = false,
    VoidCallback? onTap,
    TextStyle? style,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      readOnly: readOnly || onTap != null, // 🔹 Prevents keyboard if popup
      onTap: onTap,
      style: style,
      inputFormatters: inputFormatters, // 🔹 Apply inputFormatters if provided
      decoration: InputDecoration(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (labelIcon != null) ...[
              Icon(labelIcon, size: 18, color: Colors.blueGrey),
              const SizedBox(width: 6),
            ] else if (labelImage != null) ...[
              Image(
                image: labelImage,
                width: 18,
                height: 18,
                color: Colors.blueGrey,
                colorBlendMode: BlendMode.srcIn,
              ),
              const SizedBox(width: 6),
            ],
            RichText(
              text: TextSpan(
                text: label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.black87,
                ),
                children: showAsterisk
                    ? const [
                  TextSpan(
                    text: " *",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ]
                    : [],
              ),
            ),
          ],
        ),
        hintText: hintText,
        contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
        border: InputBorder.none,
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue.shade400, width: 1.5),
        ),
        suffixIcon: onTap != null
            ? const Icon(Icons.arrow_drop_down, color: Colors.blueGrey)
            : null,
      ),
    );
  }




  static showToastMessage(String message,
      {Toast toastLength = Toast.LENGTH_SHORT}) {
    Fluttertoast.cancel();
    Fluttertoast.showToast(
        msg: message,
        toastLength: toastLength,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        textColor: Colors.white,
        backgroundColor: Colors.black,
        fontSize: 16.0);
  }

  static Future<bool> isConnected() async {
    try {
      List<InternetAddress> result = await InternetAddress.lookup(
          'google.com') /*.timeout(Duration(seconds: 5))*/;

      //
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
      //
      else {
        return false;
      }
    } on SocketException catch (_) {
      return false;
    }
  }

  static void onLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: EdgeInsets.all(15),
            child: new Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                new CircularProgressIndicator(),
                SizedBox(
                  width: 10,
                ),
                new Text("Loading"),
              ],
            ),
          ),
        );
      },
    );
  }
  static Widget buildButton({
    required String text,
    VoidCallback? onPressed,
    IconData? prefixIcon,
    Color? color,
    Color? textColor,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? ArgonColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10), // large enough for circular edges
        ),
        padding: padding,
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (prefixIcon != null) ...[
            Icon(prefixIcon, size: 18, color: textColor ?? Colors.white),
            const SizedBox(width: 8),
          ],
          Text(
            text,
            style: TextStyle(color: textColor ?? Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  static Widget buildButtonCurve({
    required String text,
    VoidCallback? onPressed,
    IconData? prefixIcon,
    Color? color,
    Color? textColor,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? ArgonColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50), // large enough for circular edges
        ),
        padding: padding,
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (prefixIcon != null) ...[
            Icon(prefixIcon, size: 18, color: textColor ?? Colors.white),
            const SizedBox(width: 8),
          ],
          Text(
            text,
            style: TextStyle(color: textColor ?? Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  static Widget buildLabeledNumberField({
    required String label,
    IconData? labelIcon, // Optional icon for the label
    String? hintText,
    TextEditingController? controller,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (labelIcon != null) ...[
              Icon(labelIcon, size: 18, color: Colors.blueGrey),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        hintText: hintText,
        contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
        border: InputBorder.none,
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue.shade400, width: 1.5),
        ),
      ),
    );
  }

  static Widget buildLabeledDateField({
    required BuildContext context,
    required String label,
    IconData? labelIcon,
    required TextEditingController controller,
    Function(DateTime)? onDateSelected,
    bool showAsterisk = false,
    String? Function(String?)? validator,
    bool isEditable = true, // default editable
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      readOnly: true, // always true to prevent keyboard input
      onTap: isEditable
          ? () async {
        FocusScope.of(context).unfocus();

        // Parse existing date in DD/MM/YYYY format
        DateTime initialDate = DateTime.now();
        if (controller.text.isNotEmpty) {
          try {
            final parts = controller.text.split('/');
            if (parts.length == 3) {
              initialDate = DateTime(
                int.parse(parts[2]),
                int.parse(parts[1]),
                int.parse(parts[0]),
              );
            }
          } catch (_) {
            initialDate = DateTime.now();
          }
        }

        // Open date picker
        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: DateTime(1900),
          lastDate: DateTime(2100),
        );

        if (picked != null) {
          String formattedDate =
              "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
          controller.text = formattedDate;
          if (onDateSelected != null) {
            onDateSelected(picked);
          }
        }
      }
          : null,
      decoration: InputDecoration(
        filled: true,
        fillColor: isEditable ? Colors.white : Colors.grey[300], // grey for read-only
        border: InputBorder.none,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (labelIcon != null) ...[
              Icon(labelIcon, size: 18, color: Colors.blueGrey),
              const SizedBox(width: 4),
            ],
            RichText(
              text: TextSpan(
                text: label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.black87,
                ),
                children: showAsterisk
                    ? const [
                  TextSpan(
                    text: " *",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ]
                    : [],
              ),
            ),
          ],
        ),
      ),
    );
  }



// Date picker function (no change)
  static Future<String> selectDate(BuildContext context) async {
    var date = '';
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );

    if (pickedDate != null) {
      date = DateFormat('dd-MM-yyyy').format(pickedDate);
    }
    return date;
  }


  // static Future<String> selectDate(BuildContext context) async {
  //   var date = '';
  //   DateTime? pickedDate = await showDatePicker(
  //     context: context,
  //     initialDate: DateTime.now(),
  //     firstDate: DateTime(1900),
  //     lastDate: DateTime.now(),
  //     initialEntryMode: DatePickerEntryMode.calendarOnly,
  //   );
  //
  //   if (pickedDate != null) {
  //     date = DateFormat('dd-MM-yyyy').format(pickedDate);
  //   }
  //   return date;
  // }

  static int calculateAge(String dateString) {
    // Define the date format (dd/MM/yyyy)
    DateFormat dateFormat = DateFormat('dd-MM-yyyy');

    // Parse the dateString to DateTime
    DateTime birthDate = dateFormat.parse(dateString);

    // Get the current date
    DateTime currentDate = DateTime.now();

    // Calculate the difference in years
    int age = currentDate.year - birthDate.year;

    // Adjust age if the current date hasn't passed the birthday yet this year
    if (currentDate.month < birthDate.month ||
        (currentDate.month == birthDate.month &&
            currentDate.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  static String convertDateFormat(String dateString) {
    // Parse the original date string (yyyy-mm-dd)
    DateTime parsedDate = DateTime.parse(dateString);

    // Format it to dd-mm-yyyy
    String formattedDate = DateFormat('dd-MM-yyyy').format(parsedDate);

    return formattedDate;
  }


  static Future<List<Patient>> loadPatients(bool toDate) async {
    final db = await DatabaseHelper.instance.database;

    String? where;
    List<Object?>? whereArgs;

    if (toDate) {
      // Today in YYYY-MM-DD format
      final today = DateTime.now();
      final todayStr =
          "${today.year.toString().padLeft(4, '0')}-"
          "${today.month.toString().padLeft(2, '0')}-"
          "${today.day.toString().padLeft(2, '0')}";

      where = 'form_id = ? AND added_on LIKE ?';
      whereArgs = [284, "$todayStr%"];
    } else {
      // Load all data for this form_id
      where = 'form_id = ?';
      whereArgs = [284];
    }

    final rows = await db.query(
      DbTables.appFormSavedData,
      where: where,
      whereArgs: whereArgs,
    );

    final loaded = rows.map((row) => Patient.fromDb(row)).toList();

    // keep UI updated
    /*setState(() {
      patients = loaded;
      filteredPatients = List.from(loaded);
    });*/

    // return the list so caller can use it too
    return loaded;
  }
  //Create Patient Registration ID
  static String createPatientRegId(String districtName, int clinicId, int userId) {
    final intToChar = {
      0: "0", 1: "1", 2: "2", 3: "3", 4: "4", 5: "5", 6: "6", 7: "7", 8: "8", 9: "9",
      10: "A", 11: "B", 12: "C", 13: "D", 14: "E", 15: "F", 16: "G", 17: "H", 18: "I", 19: "J",
      20: "K", 21: "L", 22: "M", 23: "N", 24: "O", 25: "P", 26: "Q", 27: "R", 28: "S", 29: "T",
      30: "U", 31: "V", 32: "W", 33: "X", 34: "Y", 35: "Z"
    };

    DateTime now = DateTime.now();

    String year = now.year.toString().substring(2); // Last 2 digits
    String month = intToChar[now.month] ?? now.month.toString();
    String day = intToChar[now.day] ?? now.day.toString();
    String hour = intToChar[now.hour] ?? now.hour.toString();
    String minute = now.minute.toString().padLeft(2, '0');
    String second = now.second.toString().padLeft(2, '0');

    String timestamp = "$year$month$day$hour$minute$second";

    String facility = "H${clinicId.toString().padLeft(2, '0')}";
    String userIdPrefix = userId.toString().padLeft(2, '0');
    String districtPrefix = districtName.replaceAll(" ", "").substring(0, 2).toUpperCase();

    return "$districtPrefix-$facility-$userIdPrefix$timestamp";
  }
  static Future<DeviceAppInfo> getDeviceAppInfo(int entryId) async {
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    final deviceId = androidInfo.id;

    final packageInfo = await PackageInfo.fromPlatform();
    final appVersion = packageInfo.version;

    final timestamp = DateFormat("yyyyMMddHHmmss").format(DateTime.now());
    final caseTempId = "$deviceId-$entryId";
    final recordUniqueId = "${deviceId}_$timestamp";

    return DeviceAppInfo(
      deviceId: deviceId,
      appVersion: appVersion,
      caseTempId: caseTempId,
      recordUniqueId: recordUniqueId,
      timestamp: timestamp,
    );
  }


}
