import 'dart:ui';
import 'package:SusTrack/services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Retrieve the FirebaseService instance using GetIt dependency injection
    final fbService = GetIt.instance<FirebaseService>();

    return Stack(
      children: [
        // BackdropFilter adds a blur effect to the background behind the dialog
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
          // Transparent container to occupy the entire screen and apply blur effect
          child: Container(color: Colors.black.withOpacity(0)),
        ),
        Center(
          // The main AlertDialog widget with rounded corners and custom colors
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            backgroundColor: const Color(0xFFA0D0A8), // light green background color
            contentPadding: const EdgeInsets.fromLTRB(24, 32, 24, 24),

            // Column holding the dialog's message and action buttons
            content: Column(
              mainAxisSize: MainAxisSize.min, // dialog height shrinks to fit content

              children: [
                // Confirmation text
                const Text(
                  'Are You Sure You Want to Log Out?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF0D5127), // dark green text color
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                // Row with Cancel and Confirm buttons spaced evenly
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Cancel button: closes the dialog without logging out
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7BB290), // lighter green background
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Color(0xFF0D5127)), // dark green text color
                      ),
                    ),

                    // Confirm button: logs the user out and navigates to the login screen
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D5127), // dark green background
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        // Navigate to login screen, clearing all previous routes
                        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                        
                        // Call the Firebase logout method to sign out user
                        fbService.logOut();
                      },
                      child: const Text(
                        'Confirm',
                        style: TextStyle(color: Colors.white), // white text color
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
