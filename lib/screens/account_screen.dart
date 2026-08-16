import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/manga.dart';

class AccountScreen extends StatelessWidget {
  final List<Manga> mangas;

  const AccountScreen({super.key, required this.mangas});

  String _formatReadingTime(int totalChapters) {
    final totalMinutes = totalChapters * 5;
    if (totalMinutes < 60) {
      return '${totalMinutes}m';
    }
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours < 24) {
      return '${hours}h ${minutes}m';
    }
    final days = hours ~/ 24;
    final remainingHours = hours % 24;
    return '${days}d ${remainingHours}h ${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    final readingCount = mangas
        .where(
          (m) =>
              !m.isCompleted &&
              (m.currentChapter < m.totalChapters || m.totalChapters == 0),
        )
        .length;

    final upToDateCount = mangas
        .where(
          (m) =>
              !m.isCompleted &&
              m.totalChapters > 0 &&
              m.currentChapter >= m.totalChapters,
        )
        .length;

    final completedCount = mangas.where((m) => m.isCompleted).length;

    final totalChapters = mangas.fold<int>(
      0,
      (sum, m) => sum + m.currentChapter,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          const Center(
            child: Icon(Icons.account_circle, size: 80, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Logged in as:',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              user?.email ?? 'Unknown User',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Statistics',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _buildStatCard(
                context,
                Icons.menu_book,
                readingCount.toString(),
                'Reading',
              ),
              _buildStatCard(
                context,
                Icons.update,
                upToDateCount.toString(),
                'Up to Date',
              ),
              _buildStatCard(
                context,
                Icons.done_all,
                completedCount.toString(),
                'Completed',
              ),
              _buildStatCard(
                context,
                Icons.format_list_numbered,
                totalChapters.toString(),
                'Chapters Read',
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildFullWidthStatCard(
            context,
            Icons.access_time,
            _formatReadingTime(totalChapters),
            'Total Time Reading',
            'Estimated at 5 minutes per chapter',
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).primaryColor, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildFullWidthStatCard(
    BuildContext context,
    IconData icon,
    String value,
    String label,
    String subtitle,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
