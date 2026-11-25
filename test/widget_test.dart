import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';

void main() {
  group('Project', () {
    test('fromJson maps snake_case keys from the API', () {
      final project = Project.fromJson({
        'id': 'abc-123',
        'title': 'Eco-Raft',
        'description': 'River cleaning prototype',
        'tech_stack': 'DC Motor, Conveyor Belt',
        'project_url': 'https://example.com',
        'project_image_url': null,
      });

      expect(project.id, 'abc-123');
      expect(project.techStack, 'DC Motor, Conveyor Belt');
      expect(project.projectUrl, 'https://example.com');
      expect(project.projectImageUrl, '');
    });

    test('toJson uses snake_case keys and leaves out id', () {
      const project = Project(
        id: 'abc-123',
        title: 'Eco-Raft',
        description: 'River cleaning prototype',
        techStack: 'DC Motor',
        projectUrl: 'https://example.com',
      );

      final json = project.toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json['tech_stack'], 'DC Motor');
      expect(json['project_url'], 'https://example.com');
      expect(json['project_image_url'], '');
    });
  });

  testWidgets('LoginScreen shows errors when fields are empty', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Username tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Password tidak boleh kosong!'), findsOneWidget);
  });
}
