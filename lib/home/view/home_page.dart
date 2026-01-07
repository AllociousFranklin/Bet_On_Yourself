import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart'; // Import Animate
import 'package:bet_on_yourself/wallet/wallet_bloc.dart';
import 'package:bet_on_yourself/timer/timer_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bet_on_yourself/home/view/login_page.dart';
import 'package:bet_on_yourself/ranking/view/leaderboard_page.dart';
import 'package:bet_on_yourself/history/history_page.dart';
import 'package:bet_on_yourself/settings/settings_page.dart';
import '../../timer/view/timer_page.dart';
import 'package:bet_on_yourself/witness/view/witness_feed_page.dart';
import 'package:google_fonts/google_fonts.dart'; // Added for GoogleFonts

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _taskController = TextEditingController();
  double _durationMinutes = 25;
  double _wagerAmount = 50;

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  int get _potentialReward {
    // "Deep Work" Algorithm:
    // Short sessions provide negligible returns to discourage "farming".
    // Profit scales exponentially with duration (Square Law).
    // Target: 60 mins = 100% Profit (1.0x).
    // Formula: Multiplier = (Minutes^2) / 3600
    //
    // Examples (Bet 100):
    // 15m -> +6 pts
    // 30m -> +25 pts
    // 60m -> +100 pts
    // 90m -> +225 pts

    double profitMultiplier = (_durationMinutes * _durationMinutes) / 3600;
    int profit = (_wagerAmount * profitMultiplier).round();

    // Always return at least +1 if successful, simply to be nice.
    if (profit < 1) profit = 1;

    return _wagerAmount.round() + profit;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('BET ON YOURSELF'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          BlocBuilder<WalletBloc, WalletState>(
            builder: (context, state) {
              return Container(
                margin: const EdgeInsets.only(right: 16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 15,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events,
                        color: Colors.amber, size: 22),
                    const SizedBox(width: 8),
                    Text('${state.points}',
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontSize: 16))
                        .animate(key: ValueKey(state.points))
                        .scale(duration: 200.ms, curve: Curves.easeOutBack),
                  ],
                ),
              );
            },
          ),
          // Witness Feed Entry
          IconButton(
            icon: const Icon(Icons.visibility_outlined, color: Colors.black),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WitnessFeedPage())),
          ),
        ],
      ),
      drawer: const _HomeDrawer(),
      body: Stack(
        children: [
          // 1. Subtle Animated Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF2F2F7), Color(0xFFE5E5EA)],
              ),
            ),
          ),

          // 2. Main Content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            // Metric Display
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    'VALUE CREATED',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: Colors.black38,
                                      letterSpacing: 2,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '+$_potentialReward',
                                    style:
                                        theme.textTheme.displayLarge?.copyWith(
                                      fontSize: 72,
                                      height: 0.9,
                                      color: Colors.black,
                                      letterSpacing: -4,
                                    ),
                                  )
                                      .animate(key: ValueKey(_potentialReward))
                                      .scale(
                                          duration: 150.ms,
                                          curve: Curves.easeOut),
                                ],
                              ),
                            ),

                            // Spacer replacement logic via Column spacing
                            const Spacer(),

                            const SizedBox(height: 30),

                            // THE RITUAL: COMMITMENT
                            Text("I AM COMMITTING TO:",
                                style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: 12,
                                    letterSpacing: 2,
                                    color: Colors.black45)),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _taskController,
                              style: GoogleFonts.syne(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black),
                              decoration: InputDecoration(
                                hintText: "Finish the report...",
                                hintStyle:
                                    GoogleFonts.syne(color: Colors.black26),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 20),
                              ),
                            ),

                            const SizedBox(height: 30),

                            // Duration Slider
                            _SectionLabel(
                                label: 'DURATION',
                                value: '${_durationMinutes.round()} MIN'),
                            const SizedBox(height: 10),
                            SliderTheme(
                              data: SliderThemeData(
                                trackHeight: 24,
                                activeTrackColor: Colors.black,
                                inactiveTrackColor: Colors.grey[300],
                                thumbColor: Colors.white,
                                overlayColor: Colors.black.withOpacity(0.1),
                                thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 14, elevation: 4),
                                trackShape: const RoundedRectSliderTrackShape(),
                              ),
                              child: Slider(
                                value: _durationMinutes,
                                min: 5,
                                max: 120,
                                divisions: 23,
                                onChanged: (val) {
                                  setState(() => _durationMinutes = val);
                                  HapticFeedback.selectionClick();
                                },
                              ),
                            ),

                            const SizedBox(height: 30),

                            // Stake Slider
                            BlocBuilder<WalletBloc, WalletState>(
                              builder: (context, state) {
                                double maxStake = state.points > 10
                                    ? state.points.toDouble()
                                    : 10;
                                if (_wagerAmount > maxStake)
                                  _wagerAmount = maxStake;

                                return Column(
                                  children: [
                                    _SectionLabel(
                                        label: 'STAKE',
                                        value: '${_wagerAmount.round()} PTS'),
                                    const SizedBox(height: 10),
                                    SliderTheme(
                                      data: SliderThemeData(
                                        trackHeight: 24,
                                        activeTrackColor:
                                            Colors.black87, // More stoic color
                                        inactiveTrackColor: Colors.grey[300],
                                        thumbColor: Colors.white,
                                        overlayColor:
                                            Colors.black.withOpacity(0.2),
                                        thumbShape: const RoundSliderThumbShape(
                                            enabledThumbRadius: 14,
                                            elevation: 4),
                                        trackShape:
                                            const RoundedRectSliderTrackShape(),
                                      ),
                                      child: Slider(
                                        value: _wagerAmount,
                                        min: 10,
                                        max: maxStake,
                                        divisions: (maxStake / 10)
                                            .clamp(1, 100)
                                            .toInt(),
                                        onChanged: (val) {
                                          setState(() => _wagerAmount = val);
                                          HapticFeedback.selectionClick();
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),

                            const SizedBox(height: 40),

                            // Action Button
                            SizedBox(
                              width: double.infinity,
                              height: 72,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                  elevation: 10,
                                ),
                                onPressed: () {
                                  final text = _taskController.text.trim();

                                  // 1. Vague Word Check
                                  final vagueWords = [
                                    'work',
                                    'study',
                                    'stuff',
                                    'things',
                                    'learning',
                                    'coding',
                                    'reading'
                                  ];
                                  if (vagueWords.contains(text.toLowerCase()) ||
                                      text.split(' ').length < 2) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(SnackBar(
                                      content: Text(
                                          "This is vague. Vagueness is how focus escapes.",
                                          style: GoogleFonts.outfit(
                                              fontWeight: FontWeight.bold)),
                                      backgroundColor: Colors.red,
                                      duration: const Duration(seconds: 3),
                                    ));
                                    return;
                                  }

                                  // 2. Length/Effort Check
                                  if (text.length < 10) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(SnackBar(
                                      content: Text(
                                          "Specify the outcome. 'Code' is not a commitment.",
                                          style: GoogleFonts.outfit(
                                              fontWeight: FontWeight.bold)),
                                      backgroundColor: Colors.red,
                                      duration: const Duration(seconds: 3),
                                    ));
                                    return;
                                  }

                                  final wallet = context.read<WalletBloc>();
                                  if (wallet.state.points >= _wagerAmount) {
                                    HapticFeedback.heavyImpact();
                                    wallet.add(UpdateBalance(
                                        -_wagerAmount.toInt(),
                                        reason: 'Pledge: $text'));

                                    context.read<TimerBloc>().add(TimerStarted(
                                        duration:
                                            (_durationMinutes * 60).toInt()));

                                    Navigator.of(context).push(
                                        MaterialPageRoute(
                                            builder: (_) => TimerPage(
                                                reward: _potentialReward,
                                                taskCommitment: text)));
                                  }
                                },
                                child: Text('INITIATE RITUAL',
                                    style: GoogleFonts.syne(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 2,
                                        fontSize: 18)),
                              ),
                            ),

                            const SizedBox(height: 16),
                            Center(
                              child: Text("WITNESS: THE COMMUNITY",
                                  style: GoogleFonts.outfit(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                      letterSpacing: 2)),
                            ),

                            const SizedBox(height: 40),
                          ],
                        ).animate().fade(duration: 600.ms).slideY(
                            begin: 0.05, end: 0, curve: Curves.easeOutQuad),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Extracted Drawer for cleanliness (kept logic same)
class _HomeDrawer extends StatelessWidget {
  const _HomeDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.black),
            accountName: Text(
                FirebaseAuth.instance.currentUser?.displayName ?? 'Guest User',
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white)),
            accountEmail: Text(
                FirebaseAuth.instance.currentUser?.email ??
                    'Sign in to sync data',
                style: GoogleFonts.outfit(color: Colors.white70)),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.amber,
              child: Text(
                (FirebaseAuth.instance.currentUser?.displayName ?? 'G')[0]
                    .toUpperCase(),
                style: GoogleFonts.syne(
                    fontSize: 24,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Colors.black),
            title: const Text('Home'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.emoji_events, color: Colors.amber),
            title: const Text('Global Rankings'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              if (FirebaseAuth.instance.currentUser == null) {
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const LoginPage()));
              } else {
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LeaderboardPage()));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: Colors.blueAccent),
            title: const Text('Betting History'),
            onTap: () {
              Navigator.pop(context);
              if (FirebaseAuth.instance.currentUser == null) {
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const LoginPage()));
              } else {
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HistoryPage()));
              }
            },
          ),
          const Divider(color: Colors.black12),
          ListTile(
            leading: const Icon(Icons.settings, color: Colors.grey),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              if (FirebaseAuth.instance.currentUser == null) {
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const LoginPage()));
              } else {
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsPage()));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.login, color: Colors.grey),
            title: Text(
                FirebaseAuth.instance.currentUser == null
                    ? 'Login / Sign Up'
                    : 'Switch Account',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const LoginPage()));
            },
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final String value;
  const _SectionLabel({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.black38, fontSize: 12, letterSpacing: 2)),
        Text(value,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontSize: 20)),
      ],
    );
  }
}
