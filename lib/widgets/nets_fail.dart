import 'package:flutter/material.dart';

class NETSFail extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset('images/redCross.png', width: MediaQuery.of(context).size.width * 0.5),
        SizedBox(height: 10),
        Text('Transaction Failed!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
    ]);
  }
}