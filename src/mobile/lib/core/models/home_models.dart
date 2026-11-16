/// Resposta do `GET /api/v1/responsavel/home`.
/// Espelha `HomeResponsavelDto` do backend

library;

class HomeResponsavel {
  const HomeResponsavel({
    required this.responsavelId,
    required this.nomeResponsavel,
    required this.notificacoesNaoLidas,
  });

  final String responsavelId;

  final String nomeResponsavel;

  final int notificacoesNaoLidas;

  String get primeiroNome {
    final partes = nomeResponsavel.trim().split(RegExp(r'\s+'));
    return partes.first;
  }

  factory HomeResponsavel.fromJson(Map<String, dynamic> json) {
    final responsavel =
        json['responsavel'] as Map<String, dynamic>? ?? const {};
    return HomeResponsavel(
      responsavelId: responsavel['id'] as String? ?? '',
      nomeResponsavel: responsavel['nome'] as String? ?? '',
      notificacoesNaoLidas:
          (json['notificacoesNaoLidas'] as num?)?.toInt() ?? 0,
    );
  }
}
