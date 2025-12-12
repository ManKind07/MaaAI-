import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart'; // REQUIRED: Add shared_preferences to pubspec.yaml
import 'dart:math';

// ---------------------------------------------------------------------------
// 1. APP ENTRY POINT & THEME CONFIGURATION
// ---------------------------------------------------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Preserving your credentials
    await Supabase.initialize(
      url: 'https://xlqbybfhkmgntrxkuhxt.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhscWJ5YmZoa21nbnRyeGt1aHh0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU0NjUwMzUsImV4cCI6MjA4MTA0MTAzNX0.WwhG2o_mvEdk1wro60Twl42ex2zri-_uyzse5zlsv5o',
    );

    runApp(const MaaApp());
    // ignore: unused_catch_stack
  } catch (e, stack) {
    // Fallback UI to prevent "White Screen of Death" in Release mode if init fails
    runApp(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 60,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Startup Failed",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Error: $e\n\nPossible fix: Ensure 'android.permission.INTERNET' is in your AndroidManifest.xml",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}