import 'package:flutter/material.dart';

class InvoiceTemplate {
  final int id;
  final String name;
  final String description;
  final Color color;
  final String iconPath;

  InvoiceTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.color,
    required this.iconPath,
  });
}