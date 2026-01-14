import 'package:flutter/material.dart';

enum MinistryGroup {
  soune,
  fujin,
  seinen,
  gakusei,
  koukousei,
  chuugakusei,
  kodomo;

  String get label {
    switch (this) {
      case MinistryGroup.soune:
        return '壮年';
      case MinistryGroup.fujin:
        return '婦人';
      case MinistryGroup.seinen:
        return '青年';
      case MinistryGroup.gakusei:
        return '学生';
      case MinistryGroup.koukousei:
        return '高校生';
      case MinistryGroup.chuugakusei:
        return '中学生';
      case MinistryGroup.kodomo:
        return '子ども';
    }
  }

  Color get color {
    switch (this) {
      case MinistryGroup.soune:
        return Colors.blueGrey;
      case MinistryGroup.fujin:
        return Colors.pinkAccent;
      case MinistryGroup.seinen:
        return Colors.blue;
      case MinistryGroup.gakusei:
        return Colors.orange;
      case MinistryGroup.koukousei:
        return Colors.green;
      case MinistryGroup.chuugakusei:
        return Colors.teal;
      case MinistryGroup.kodomo:
        return Colors.lightGreen;
    }
  }
}
