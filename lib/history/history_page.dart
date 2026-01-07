import 'package:bet_on_yourself/ranking/leaderboard_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F5F7),
        appBar: AppBar(
            title: const Text('HISTORY', style: TextStyle(color: Colors.black)),
            backgroundColor: Colors.transparent,
            iconTheme: const IconThemeData(color: Colors.black)),
        body: const Center(
            child: Text('Login to view history',
                style: TextStyle(color: Colors.black))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7), // Light gray
      appBar: AppBar(
        title: const Text('TRANSACTION LOG',
            style: TextStyle(
                letterSpacing: 2,
                fontWeight: FontWeight.w900,
                color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: LeaderboardRepository().getUserHistory(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.black));
          }
          final history = snapshot.data ?? [];

          if (history.isEmpty) {
            return const Center(
                child: Text('No history yet.',
                    style: TextStyle(color: Colors.black54)));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: history.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = history[index];
              final amount = item['amount'] as int;
              final reason = item['reason'] as String;
              final balance = item['balanceAfter'] as int;
              final isGain = amount >= 0;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(reason,
                            style: const TextStyle(
                                color: Colors.black, // Dark text
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('Balance: $balance',
                            style: const TextStyle(
                                color: Colors.black54, fontSize: 12)),
                      ],
                    ),
                    Text(
                      '${isGain ? "+" : ""}$amount',
                      style: TextStyle(
                          color: isGain ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w900,
                          fontSize: 18),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
