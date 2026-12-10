// ignore_for_file: only_kit_pieces
import 'package:flutter/material.dart';

void showsRawNotice(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('')));
}
