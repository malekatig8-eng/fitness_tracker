import 'package:flutter/material.dart';

void openAppPage(BuildContext context, String routeName) {
  Navigator.pushNamedAndRemoveUntil(
    context,
    routeName,
    (route) => route.isFirst,
  );
}

void openMainTab(BuildContext context, int index, int current) {
  if (index == current) return;
  const routes = ['/home', '/routines', '/exercises', '/profile'];
  openAppPage(context, routes[index]);
}
