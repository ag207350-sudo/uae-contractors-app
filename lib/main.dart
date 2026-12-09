import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.projectUrl,
    anonKey: SupabaseConfig.publishableKey,
  );
  runApp(const UaeContractorsApp());
}

class UaeContractorsApp extends StatelessWidget {
  const UaeContractorsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مقاولين الإمارات',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const ConnectionCheckScreen(),
    );
  }
}

class ConnectionCheckScreen extends StatefulWidget {
  const ConnectionCheckScreen({super.key});

  @override
  State<ConnectionCheckScreen> createState() => _ConnectionCheckScreenState();
}

class _ConnectionCheckScreenState extends State<ConnectionCheckScreen> {
  String _status = 'جاري فحص الاتصال...';

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    try {
      final rows = await Supabase.instance.client.from('projects').select('id').limit(1);
      setState(() => _status = 'تم الاتصال بنجاح (${rows.length})');
    } catch (e) {
      setState(() => _status = 'فشل الاتصال: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('مقاولين الإمارات')),
        body: Center(child: Text(_status, textAlign: TextAlign.center)),
      ),
    );
  }
}
