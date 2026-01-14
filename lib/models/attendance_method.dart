import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

enum AttendanceMethod {
  inPerson,
  youtube,
  meet;

  String get label {
    switch (this) {
      case AttendanceMethod.inPerson:
        return '会堂';
      case AttendanceMethod.youtube:
        return 'YouTube';
      case AttendanceMethod.meet:
        return 'Meet';
    }
  }

  IconData get icon {
    switch (this) {
      case AttendanceMethod.inPerson:
        return PhosphorIconsFill.church;
      case AttendanceMethod.youtube:
        return PhosphorIconsFill.youtubeLogo;
      case AttendanceMethod.meet:
        return PhosphorIconsFill.videoCamera;
    }
  }

  Color get color {
    switch (this) {
      case AttendanceMethod.inPerson:
        return Colors.green; // AppColors.success
      case AttendanceMethod.youtube:
        return Colors.red;
      case AttendanceMethod.meet:
        return Colors.blue;
    }
  }
}
