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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مشاريع المقاولات'),
        actions: [
          IconButton(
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
              padding: const EdgeInsets.all(12),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text('${project.emirate} • ${project.specialty}'),
                        if (project.description != null &&
                            project.description!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(project.description!),
                        ],
                        if (project.phone != null &&
                            project.phone!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('التواصل: ${project.phone!}'),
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
