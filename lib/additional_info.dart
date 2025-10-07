import 'package:flutter/material.dart';

class AddInfo extends StatelessWidget {
  final IconData icon ;
  final String label ;
  final String value ;
  const AddInfo({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 50),
        SizedBox(height: 10),
        Text(
          label,
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 15),
        Text(
          value,
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
