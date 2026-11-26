import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_colors.dart';
import '../screens/home_screens.dart';

class AskName extends StatelessWidget {
  const AskName({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      body: Center(
        child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 55.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Text("Hey Buddy!",
                  style: GoogleFonts.poppins(
                    fontSize: 20
                  )



                ),
                Text("Wanna tell me your name?",
                  style: GoogleFonts.poppins(
                      fontSize: 20
                  )
                ),
                TextField(
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                    hintText: 'Enter your name',
                    contentPadding: EdgeInsets.zero,
                  ),
                  onSubmitted: (String enteredName) async {
                    final trimmedName = enteredName.trim();
                    if (trimmedName.isNotEmpty) {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setString('userName', trimmedName);

                      if (context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HomeScreen(userName: trimmedName),
                          ),
                        );
                      }
                    }
                  },
                )

              ],
            )

            )

      ),
    );
  }
}
