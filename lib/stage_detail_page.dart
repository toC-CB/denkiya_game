import 'work_page.dart';
import 'package:material_ui/material_ui.dart';

class StageDetailPage extends StatelessWidget {
  const StageDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('照明交換'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '依頼内容',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'リビングの照明が点灯しません。\n原因を調査して修理してください。',
            ),

            const SizedBox(height: 20),

            const Text('報酬: 1,000円'),

            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const WorkPage(),
    ),
  );
},
              child: const Text('作業開始'),
            ),
          ],
        ),
      ),
    );
  }
}