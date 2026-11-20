import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'carteira_vacinal.dart';

// RF-105: próxima dose
class ProximaDoseScreen extends StatelessWidget {
  const ProximaDoseScreen({
    super.key,
    required this.baseUrl,
    required this.token,
    required this.criancaId,
    this.client,
    this.hoje,
  });

  final String baseUrl;
  final String token;
  final String criancaId;

  // só nos testes
  final http.Client? client;
  final DateTime? hoje;

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Próxima dose'),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
        ],
      ),
      child: SafeArea(
        child: CarteiraVacinal(
          baseUrl: baseUrl,
          token: token,
          criancaId: criancaId,
          client: client,
          hoje: hoje,
        ),
      ),
    );
  }
}
