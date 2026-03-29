import 'package:flutter/material.dart';

class UIHelper {
  static double h(BuildContext context, double v) =>
      MediaQuery.of(context).size.height * (v / 812);

  static double w(BuildContext context, double v) =>
      MediaQuery.of(context).size.width * (v / 375);
}
