// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';

class MyButton extends StatelessWidget {
  final void Function()? onTap;
  final String text;

  const MyButton({super.key, required this.onTap, required this.text});
  @override
  Widget build(BuildContext context) {
    return //we should be able to tap the button so we use HGesture detector
    GestureDetector(
      onTap: onTap,
      child: Container(
        width:
            double.infinity, // so that the login button can extend (not in yt )
        //padding inside
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          //color of button
          color: Theme.of(context).colorScheme.tertiary,

          //curved corners
          borderRadius: BorderRadius.circular(12),
        ),
        child:
            Center // so that the login button can extend (not in yt )
            (
              child: Text(
                text,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
      ),
    );
  }
}
