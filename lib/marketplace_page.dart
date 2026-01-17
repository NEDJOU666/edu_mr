import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'supabase_api_service.dart';

class Review {
  final String user;
  final String comment;
  final int rating;
  Review(this.user, this.comment, this.rating);
}

enum ProjectStatus { open, applied, inProgress, completed }

class _Project {
  final String title;
  final String company;
  final String pay;
  final IconData icon;
  ProjectStatus status;
  DateTime? deadline;
  List<Review> reviews = [];
  double get averageRating => reviews.isEmpty ? 0 : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
  _Project(this.title, this.company, this.pay, this.icon, {this.status = ProjectStatus.open, this.deadline});
}


class MarketplacePage extends StatefulWidget {
  const MarketplacePage({super.key});

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
    void _showReviews(_Project project) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) {
          double userRating = 0;
          final TextEditingController reviewController = TextEditingController();
          return Padding(
            padding: MediaQuery.of(context).viewInsets,
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(project.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (project.reviews.isEmpty)
                    const Text('No reviews yet.'),
                  ...project.reviews.reversed.take(5).map((r) => ListTile(
                    leading: const Icon(Icons.person, color: Colors.purple),
                    title: Row(
                      children: [
                        Text(r.user, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        _starRow(r.rating),
                      ],
                    ),
                    subtitle: Text(r.comment),
                  )),
                  const Divider(),
                  const Text('Add your review:'),
                  RatingBar.builder(
                    initialRating: 0,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemSize: 28,
                    itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (rating) => userRating = rating,
                  ),
                  TextField(
                    controller: reviewController,
                    decoration: const InputDecoration(hintText: 'Write a review...'),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (userRating > 0 && reviewController.text.trim().isNotEmpty) {
                          setState(() {
                            project.reviews.add(Review('You', reviewController.text.trim(), userRating.toInt()));
                          });
                          Navigator.pop(context);
                        }
                      },
                      child: const Text('Submit'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    Widget _starRow(int rating) {
      return Row(
        children: List.generate(5, (i) => Icon(
          i < rating ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 16,
        )),
      );
    }
  final TextEditingController _searchController = TextEditingController();
  final List<_Project> _allProjects = [];
  bool _loading = true;
  Future<void> _fetchProjects() async {
    setState(() { _loading = true; });
    try {
      final api = SupabaseApiService();
      final data = await api.getProjects();
      final projects = data.map((p) => _Project(
        p['title'] ?? '',
        p['company'] ?? '',
        p['pay'] ?? '',
        Icons.work,
        status: ProjectStatus.open,
        deadline: p['deadline'] != null ? DateTime.tryParse(p['deadline']) : null,
      )).toList();
      setState(() {
        _allProjects.clear();
        _allProjects.addAll(projects);
        _filteredProjects = List.from(_allProjects);
        _loading = false;
      });
    } catch (e) {
      setState(() { _loading = false; });
      // Optionally show error
    }
  }

    void _showDeadlines() {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) {
          final projectsWithDeadlines = _allProjects.where((p) => p.deadline != null).toList()
            ..sort((a, b) => a.deadline!.compareTo(b.deadline!));
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Project Deadlines', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 12),
                if (projectsWithDeadlines.isEmpty)
                  const Text('No deadlines set.'),
                ...projectsWithDeadlines.map((p) => ListTile(
                  leading: Icon(p.icon, color: Colors.purple),
                  title: Text(p.title),
                  subtitle: Text('Due: ${DateFormat('yMMMd').format(p.deadline!)}'),
                  trailing: p.deadline!.isBefore(DateTime.now())
                    ? const Text('Overdue', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
                    : null,
                )),
              ],
            ),
          );
        },
      );
    }
  List<_Project> _filteredProjects = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _fetchProjects();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProjects = _allProjects.where((p) =>
        p.title.toLowerCase().contains(query) ||
        p.company.toLowerCase().contains(query)
      ).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A148C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Marketplace', style: TextStyle(color: Colors.white)),
      ),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF9C27B0), Color(0xFFE1BEE7)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 60),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Industry Projects",
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.calendar_today, color: Colors.white),
                      tooltip: 'View Deadlines',
                      onPressed: _showDeadlines,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search projects or companies...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Floating White Card
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  padding: const EdgeInsets.all(25),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Available Gigs", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      if (_loading)
                        const Center(child: CircularProgressIndicator())
                      else if (_filteredProjects.isEmpty)
                        const Center(child: Text('No projects available.'))
                      else
                        ..._filteredProjects.map((p) => _projectItem(p)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _projectItem(_Project p) {
    final deadlineStr = p.deadline != null ? 'Due: ${DateFormat('yMMMd').format(p.deadline!)}' : null;
    return InkWell(
      onTap: () {
        // Replace 'id' with your actual project ID field
        Navigator.pushNamed(context, '/project-details', arguments: {
          'id': p.title, // Use real ID if available
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFFF3E5F5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(p.icon, color: const Color(0xFF9C27B0)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(p.company),
                  const SizedBox(height: 4),
                  _statusLabel(p.status),
                  if (deadlineStr != null)
                    Text(deadlineStr, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  Row(
                    children: [
                      _starRow(p.averageRating.round()),
                      const SizedBox(width: 4),
                      Text(p.reviews.isEmpty ? 'No ratings' : p.averageRating.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
                      TextButton(
                        onPressed: () => _showReviews(p),
                        child: const Text('Reviews', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text(p.pay, style: const TextStyle(color: Color(0xFF9C27B0), fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (p.status == ProjectStatus.open)
                  ElevatedButton(
                    onPressed: () {
                      setState(() { p.status = ProjectStatus.applied; });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      minimumSize: const Size(80, 32),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Apply', style: TextStyle(fontSize: 12)),
                  )
                else if (p.status == ProjectStatus.applied)
                  const Text('Applied', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))
                else if (p.status == ProjectStatus.inProgress)
                  const Text('In Progress', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))
                else if (p.status == ProjectStatus.completed)
                  const Text('Completed', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusLabel(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.open:
        return const Text('Open', style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold, fontSize: 12));
      case ProjectStatus.applied:
        return const Text('Applied', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12));
      case ProjectStatus.inProgress:
        return const Text('In Progress', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12));
      case ProjectStatus.completed:
        return const Text('Completed', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12));
    }
  }
}