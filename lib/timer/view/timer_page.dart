import 'dart:math';
import 'package:audioplayers/audioplayers.dart'; // Audio
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bet_on_yourself/witness/witness_repository.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bet_on_yourself/timer/timer_bloc.dart';
import 'package:bet_on_yourself/wallet/wallet_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class TimerPage extends StatefulWidget {
  final int reward;
  final String taskCommitment; // The Ritual

  const TimerPage(
      {super.key, required this.reward, required this.taskCommitment});

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> with WidgetsBindingObserver {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _hasFailed = false;

  // Ruthless Truths
  final List<String> _avoidanceMessages = [
    "You chose relief over responsibility.",
    "This is what avoidance looks like.",
    "Comfort is the enemy of achievement."
  ];
  final List<String> _impatienceMessages = [
    "Discomfort ended this session, not difficulty.",
    "Patience is a skill. You just failed it.",
    "You quit because it got boring."
  ];
  final List<String> _dishonestyMessages = [
    "You broke the agreement you set.",
    "Your word meant nothing today.",
    "Don't lie to yourself about why you quit."
  ];

  bool _showPresenceCheck = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Psychological Pressure: Random 'Presence Checks'
    _schedulePresenceCheck();
  }

  void _schedulePresenceCheck() {
    // Every 3-8 minutes
    Future.delayed(Duration(minutes: 3 + Random().nextInt(5)), () {
      if (!mounted || _hasFailed) return;
      setState(() => _showPresenceCheck = true);
      HapticFeedback.lightImpact(); // Subtle tap

      // Hide after 8 seconds
      Future.delayed(const Duration(seconds: 8), () {
        if (mounted) setState(() => _showPresenceCheck = false);
        _schedulePresenceCheck(); // Schedule next
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Stop observing
    _audioPlayer.dispose();
    super.dispose();
  }

  // THE ANTI-CHEAT SYSTEM
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If user leaves the app (Paused/Inactive) and hasn't failed yet
    if ((state == AppLifecycleState.paused ||
            state == AppLifecycleState.inactive) &&
        !_hasFailed) {
      // Check if timer is still running (or rather, if we are still on this page and not finished)
      // We can infer run state: logic doesn't stop just because we minimize,
      // but we want to catch the *act* of minimizing.

      _handleFocusBroken();
    }
  }

  Future<void> _handleFocusBroken() async {
    if (_hasFailed) return; // Prevent double trigger
    setState(() => _hasFailed = true);

    // Stop and Log
    context.read<TimerBloc>().add(TimerReset());
    WitnessRepository().publishLog(
      commitment: widget.taskCommitment,
      isSuccess: false,
      durationMinutes: 0, // Using 0 to signify incomplete/interrupted
    );

    // 1. Play Alarm/Beep
    try {
      // Using a standard beep sound from online or asset if available.
      // Fallback: This is a hosted beep sound.
      await _audioPlayer.play(UrlSource(
          'https://actions.google.com/sounds/v1/alarms/beep_short.ogg'));
    } catch (e) {
      debugPrint("Audio Error: $e");
    }

    if (!mounted) return;

    // Categorize Failure based on randomness for now (or duration in future)
    String message;
    final r = Random().nextInt(3);
    if (r == 0)
      message = _avoidanceMessages[Random().nextInt(_avoidanceMessages.length)];
    else if (r == 1)
      message =
          _impatienceMessages[Random().nextInt(_impatienceMessages.length)];
    else
      message =
          _dishonestyMessages[Random().nextInt(_dishonestyMessages.length)];

    // 2. Show Failure Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text("STANDARDS BREACHED",
            style: GoogleFonts.syne(
                color: Colors.red, fontWeight: FontWeight.w900)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message,
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            const Text("Stake Forfeited.",
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 8),
            Text("Witnessed by the Community.",
                style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Dialog
              if (mounted) Navigator.pop(context); // Page
            },
            child: const Text("ACCEPT",
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showReflectionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text("REFLECTION",
            style: GoogleFonts.syne(fontWeight: FontWeight.w900)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("You committed to:",
                style: GoogleFonts.outfit(color: Colors.black54)),
            const SizedBox(height: 4),
            Text('"${widget.taskCommitment}"',
                style: GoogleFonts.syne(
                    fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 20),
            Text("Did you finish what you promised?",
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Log as failure (dishonesty/incomplete) if they say NO
              WitnessRepository().publishLog(
                commitment: widget.taskCommitment,
                isSuccess: false,
                durationMinutes: 0, // Incomplete
              );
              // NO REWARD. Partial penalty implies just losing time/effort here.
              // Logic: You kept focus (didn't quit app), but didn't finish task.
              // Result: Refund wager? Or just 0 profit?
              // "Stoic Mentor" says: If you focused but failed task, you kept the integrity of the session at least.
              // We will give them their wager back (0 nett change) or maybe a small consolation?
              // For simplicity/ruthlessness: NO PROFIT. You get your wager back (since you didn't break 'App' rules), but no completion bonus.

              // Actually, simply doing nothing here means they lost the wager (since it was deducted at start).
              // So saying "No" means they lose the wager too. That's HIGH STAKES.
              // Let's stick to: "No" = No Reward (Net Loss).
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("NO", style: TextStyle(color: Colors.black54)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Pop Reflection
              _showGravityDialog(context); // Show Gravity
            },
            child: const Text("YES",
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.w900)),
          )
        ],
      ),
    );
  }

  void _showGravityDialog(BuildContext context) {
    // Grant points quietly
    context.read<WalletBloc>().add(UpdateBalance(widget.reward,
        reason: 'Honored: ${widget.taskCommitment}'));

    // Log Success to Witness Feed
    WitnessRepository().publishLog(
        commitment: widget.taskCommitment,
        isSuccess: true,
        durationMinutes: 25 // Just a placeholder for the MVP
        );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("You did what you said\nyou would do.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.syne(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black)),
              const SizedBox(height: 40),
              Text("+${widget.reward} PTS",
                  style: GoogleFonts.outfit(
                      color: Colors.black38, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );

    // Auto close after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context); // Pop Gravity
        Navigator.pop(context); // Pop TimerPage
      }
    });
  }

  String _formatTime(int duration) {
    final minutes = (duration / 60).floor().toString().padLeft(2, '0');
    final seconds = (duration % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TimerBloc, TimerState>(
      listenWhen: (prev, curr) => curr is TimerRunComplete,
      listener: (context, state) {
        if (state is TimerRunComplete && !_hasFailed) {
          // Only win if not failed
          // No confetti. No cheering. Just reflection.
          HapticFeedback.mediumImpact(); // Subtle hint.
          _showReflectionDialog(context);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: _hasFailed
              ? Colors.red.shade50
              : const Color(0xFFF5F5F7), // Red tint if failed
          body: Stack(
            alignment: Alignment.center,
            children: [
              // 1. The Core UI (Fades out during Presence Check)
              AnimatedOpacity(
                duration: const Duration(milliseconds: 500),
                opacity: _showPresenceCheck ? 0.2 : 1.0,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // The One Sentence Reminder
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        widget.taskCommitment.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.syne(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: _hasFailed ? Colors.red : Colors.black,
                          letterSpacing: 1,
                        ),
                      ),
                    ),

                    const SizedBox(height: 80),

                    // The "Breathing Ring" (No Progress Bar, No Numbers)
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Breathing Animation
                        Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: _hasFailed
                                    ? Colors.red.withOpacity(0.2)
                                    : Colors.black.withOpacity(0.1),
                                width: 2),
                          ),
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scaleXY(
                                begin: 1.0,
                                end: 1.2,
                                duration: 4000.ms,
                                curve: Curves
                                    .easeInOutSine), // Slow, calm deep breath

                        // Simple Center Dot to anchor eyes
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _hasFailed ? Colors.red : Colors.black,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 120),

                    // Optional: A very subtle indication that system is active?
                    Text(
                      _hasFailed ? "INTEGRITY LOST" : "DO THE WORK",
                      style: GoogleFonts.outfit(
                          color: _hasFailed ? Colors.red : Colors.black26,
                          letterSpacing: 4,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                    const SizedBox(height: 20),
                    if (!_hasFailed)
                      Text("WITNESSED BY: THE COMMUNITY",
                          style: GoogleFonts.outfit(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.withOpacity(0.5),
                              letterSpacing: 2)),
                  ],
                ),
              ),

              // 2. The Presence Check Overlay
              if (_showPresenceCheck)
                Center(
                  child: Text(
                    "Are you doing what\nyou committed to?",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.syne(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                  ).animate().fade(duration: 500.ms),
                ),
            ],
          ),
        );
      },
    );
  }
}
