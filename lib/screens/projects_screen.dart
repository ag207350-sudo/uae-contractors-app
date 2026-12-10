import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../add_project_screen.dart';
import '../models/project_model.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  late Future<List<ProjectModel>> _projectsFuture;

  @override
  void initState() {
    super.initState();
    _projectsFuture = _fetchProjects();
  }

  Future<List<ProjectModel>> _fetchProjects() async {
    final response = await Supabase.instance.client
        .from('projects')
        .select()
        .order('created_at', ascending: false);

    final list = response as List<dynamic>;
    return list
        .map((item) => ProjectModel.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> _refreshProjects() async {
    setState(() {
      _projectsFuture = _fetchProjects();
    });
    await _projectsFuture;
  }

  Widget _buildStageImage(String url, String badgeText) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        fit: StackFit.expand,
        children: [
          url.trim().isNotEmpty
              ? Image.network(
                  url.trim(),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFF1F5F9),
                    alignment: Alignment.center,
                    child: const Icon(Icons.image_not_supported_outlined),
                  ),
                )
              : Container(
                  color: const Color(0xFFF1F5F9),
                  alignment: Alignment.center,
                  child: const Icon(Icons.photo_outlined),
                ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.72),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('مشاريع المقاولات - الإمارات'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: _refreshProjects,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddProjectScreen()),
          );
          if (added == true) {
            await _refreshProjects();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('إضافة مشروع'),
      ),
      body: FutureBuilder<List<ProjectModel>>(
        future: _projectsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'تعذر تحميل المشاريع: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final projects = snapshot.data ?? [];
          if (projects.isEmpty) {
            return const Center(
              child: Text('لا توجد مشاريع بعد، أضف أول مشروع الآن'),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshProjects,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                project.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Chip(
                              label: Text(project.emirate),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          project.specialty,
                          style: const TextStyle(color: Color(0xFF475569)),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 150,
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildStageImage(
                                  project.beforeImageUrl,
                                  'قبل',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildStageImage(
                                  project.afterImageUrl,
                                  'بعد',
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (project.description != null &&
                            project.description!.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(project.description!.trim()),
                        ],
                        if (project.phone != null &&
                            project.phone!.trim().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.phone_outlined, size: 18),
                              const SizedBox(width: 6),
                              Text(project.phone!.trim()),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
