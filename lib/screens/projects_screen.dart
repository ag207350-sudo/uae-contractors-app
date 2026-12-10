import '../add_project_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/project_model.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _supabase = Supabase.instance.client;
  late Future<List<ProjectModel>> _projectsFuture;

  @override
  void initState() {
    super.initState();
    _projectsFuture = _fetchProjects();
  }

  Future<List<ProjectModel>> _fetchProjects() async {
    final response = await _supabase
        .from('projects')
        .select('id, title, emirate, specialty, before_image_url, after_image_url, description')
        .order('created_at', ascending: false);

    return (response as List)
        .map((row) => ProjectModel.fromMap(Map<String, dynamic>.from(row)))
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مقاولين الإمارات'),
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
                child: Text('لا توجد مشاريع مضافة حالياً'),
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
                          if (project.afterImageUrl.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                project.afterImageUrl,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                              ),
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
      ),
    );
  }
}
