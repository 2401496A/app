import 'package:flutter/material.dart';

class NETSSuccess extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset('images/greenTick.png', width: MediaQuery.of(context).size.width * 0.5),
        SizedBox(height: 10),
        Text('Transaction Successful!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
    ]);
  }
}