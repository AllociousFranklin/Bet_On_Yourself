import 'package:bet_on_yourself/witness/witness_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WitnessFeedPage extends StatelessWidget {
  const WitnessFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "THE WITNESS LOG",
          style: GoogleFonts.syne(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 2),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: WitnessRepository().getWitnessFeed(),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Center(child: Text("Connection lost."));
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return Center(
              child: Text(
                "The void is silent.",
                style: GoogleFonts.outfit(color: Colors.grey),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: docs.length,
            separatorBuilder: (c, i) =>
                const Divider(height: 30, color: Colors.black12),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final status = data['status'] ?? 'UNKNOWN';
              final isHonored = status == 'HONORED';
              final commitment = data['commitment'] ?? 'Something';
              final duration = data['duration_minutes'] ?? 0;
              final timestamp =
                  (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
              final timeAgo = _timeAgo(timestamp);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(isHonored ? Icons.check_circle : Icons.broken_image,
                          size: 16,
                          color: isHonored
                              ? Colors.black54
                              : Colors.red.withOpacity(0.7)),
                      const SizedBox(width: 8),
                      Text(
                        "SOMEONE PLEDGED TO:",
                        style: GoogleFonts.outfit(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            letterSpacing: 1),
                      ),
                      const Spacer(),
                      Text(timeAgo,
                          style: GoogleFonts.outfit(
                              fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '"$commitment"',
                    style: GoogleFonts.syne(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        "$duration MIN",
                        style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black45),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color:
                                isHonored ? Colors.black : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(4),
                            border: isHonored
                                ? null
                                : Border.all(
                                    color: Colors.red.withOpacity(0.2))),
                        child: Text(
                          isHonored ? "HONORED" : "STAKE FORFEITED",
                          style: GoogleFonts.outfit(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isHonored ? Colors.white : Colors.red),
                        ),
                      ),
                    ],
                  ),
                ],
              ).animate().fade(duration: 400.ms).slideY(begin: 0.1, end: 0);
            },
          );
        },
      ),
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return "JUST NOW";
    if (diff.inMinutes < 60) return "${diff.inMinutes}M AGO";
    if (diff.inHours < 24) return "${diff.inHours}H AGO";
    return "${diff.inDays}D AGO";
  }
}
