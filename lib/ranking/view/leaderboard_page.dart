import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bet_on_yourself/ranking/leaderboard_repository.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: const Text('GLOBAL ELITE'), // Font handled by theme
        centerTitle: true,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: LeaderboardRepository().getLeaderboard(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
                child: Text('Error: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red)));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.black));
          }

          final users = snapshot.data ?? [];

          if (users.isEmpty) {
            return const Center(
                child: Text('No players yet. Be the first!',
                    style: TextStyle(color: Colors.black54)));
          }

          // Split Top 3 and Rest
          final top3 = users.take(3).toList();
          final rest = users.skip(3).toList();

          return CustomScrollView(
            slivers: [
              // Podium Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // 2nd Place
                      if (top3.length > 1)
                        _PodiumStep(
                            user: top3[1],
                            position: 2,
                            height: 140,
                            color: Colors.grey.shade400),
                      // 1st Place
                      if (top3.isNotEmpty)
                        _PodiumStep(
                            user: top3[0],
                            position: 1,
                            height: 180,
                            color: Colors.amber),
                      // 3rd Place
                      if (top3.length > 2)
                        _PodiumStep(
                            user: top3[2],
                            position: 3,
                            height: 110,
                            color: Colors.brown.shade300),
                    ],
                  ),
                ),
              ),

              // The List
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final user = rest[index];
                    final rank = index + 4;
                    final name = user['displayName'] ?? 'Unknown';
                    final isMe =
                        user['id'] == FirebaseAuth.instance.currentUser?.uid;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 6),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 4))
                          ],
                        ),
                        child: ListTile(
                          leading: _buildAvatar(user['displayName'], 40),
                          title: Text(
                            isMe ? "$name (You)" : name,
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isMe ? Colors.blueAccent : Colors.black87,
                            ),
                          ),
                          subtitle: Row(
                            children: [
                              Text(
                                "${user['score']} PTS",
                                style: GoogleFonts.syne(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black54),
                              ),
                              const SizedBox(width: 8),
                              // Integrity Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                    color: (user['integrity'] ?? 0) > 90
                                        ? Colors.green.shade50
                                        : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                        color: (user['integrity'] ?? 0) > 90
                                            ? Colors.green.withOpacity(0.3)
                                            : Colors.transparent)),
                                child: Text(
                                  "INTEGRITY: ${(user['integrity'] ?? 0).toStringAsFixed(0)}%",
                                  style: GoogleFonts.outfit(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: (user['integrity'] ?? 0) > 90
                                          ? Colors.green.shade800
                                          : Colors.black45),
                                ),
                              )
                            ],
                          ),
                          trailing: index < 3
                              ? const Icon(Icons.emoji_events,
                                  color: Colors.amber)
                              : Text(
                                  "#$rank",
                                  style: GoogleFonts.syne(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[400]),
                                ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 8),
                        ),
                      ),
                    )
                        .animate()
                        .fade(duration: 400.ms, delay: (50 * index).ms)
                        .slideY(begin: 0.1, end: 0);
                  },
                  childCount: rest.length,
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 50)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAvatar(String? name, double size) {
    final initial = (name ?? '?')[0].toUpperCase();
    // Deterministic color based on name
    final color = Colors
        .primaries[initial.codeUnitAt(0) % Colors.primaries.length].shade200;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(initial,
          style: GoogleFonts.syne(
              fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }
}

class _PodiumStep extends StatelessWidget {
  final Map<String, dynamic> user;
  final int position;
  final double height;
  final Color color;

  const _PodiumStep(
      {required this.user,
      required this.position,
      required this.height,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Avatar
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3)),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            radius: 24,
            child: Text((user['displayName'] ?? '?')[0].toUpperCase(),
                style: GoogleFonts.syne(
                    fontWeight: FontWeight.bold, color: Colors.black)),
          ),
        ).animate().scale(
            delay: (position * 200).ms,
            duration: 400.ms,
            curve: Curves.easeOutBack),

        const SizedBox(height: 8),

        // Bar
        Container(
          width: 80,
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
              color: color,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              boxShadow: [
                BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10))
              ]),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Text('#$position',
                    style: GoogleFonts.syne(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withOpacity(0.8))),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Text('${user['score']}',
                    style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
            ],
          ),
        ).animate().slideY(
            begin: 1,
            end: 0,
            delay: (position * 100).ms,
            duration: 600.ms,
            curve: Curves.easeOutQuart),

        const SizedBox(height: 8),

        // Name
        SizedBox(
          width: 80,
          child: Text(
            user['displayName'] ?? 'Unknown',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
