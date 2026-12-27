import 'package:material_ui/material_ui.dart';

void main() => runApp(const PengPaoPlaceholder());

class PengPaoPlaceholder extends StatelessWidget {
  const PengPaoPlaceholder({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(home: Scaffold(body: SizedBox.shrink()));
}
