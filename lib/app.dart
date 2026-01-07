import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bet_on_yourself/timer/ticker.dart';
import 'package:bet_on_yourself/timer/timer_bloc.dart';
import 'package:bet_on_yourself/wallet/wallet_bloc.dart';
import 'package:bet_on_yourself/home/view/home_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => WalletBloc()),
        BlocProvider(create: (_) => TimerBloc(ticker: const Ticker())),
      ],
      child: MaterialApp(
        title: 'Bet On Yourself',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: const Color(0xFFF2F2F7), // Apple-like gray
          primaryColor: Colors.black,
          
          // Typography System
          textTheme: GoogleFonts.outfitTextTheme().copyWith(
            displayLarge: GoogleFonts.syne(fontWeight: FontWeight.w800, color: Colors.black),
            displayMedium: GoogleFonts.syne(fontWeight: FontWeight.w800, color: Colors.black),
            displaySmall: GoogleFonts.syne(fontWeight: FontWeight.bold, color: Colors.black),
            headlineMedium: GoogleFonts.syne(fontWeight: FontWeight.bold, color: Colors.black),
            titleLarge: GoogleFonts.outfit(fontWeight: FontWeight.w800, color: Colors.black),
            bodyLarge: GoogleFonts.outfit(fontWeight: FontWeight.w500, color: Colors.black87),
            bodyMedium: GoogleFonts.outfit(color: Colors.black87),
          ),

          colorScheme: const ColorScheme.light(
            primary: Colors.black,
            secondary: Colors.amber, // Accent
            surface: Colors.white,
            onSurface: Colors.black,
          ),
          
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            centerTitle: true,
            titleTextStyle: GoogleFonts.syne(
              color: Colors.black, 
              fontWeight: FontWeight.w800, 
              letterSpacing: 1, 
              fontSize: 22
            ),
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              elevation: 8,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: GoogleFonts.syne(fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
          ),
          
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            labelStyle: GoogleFonts.outfit(color: Colors.black54),
            hintStyle: GoogleFonts.outfit(color: Colors.black38),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
             focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.black, width: 2),
            ),
          ),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}
