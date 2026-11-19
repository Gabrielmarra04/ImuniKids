/// Resposta do `GET /api/v1/responsavel/home`.
/// Espelha `HomeResponsavelDto` do backend

library;

class HomeResponsavel {
  const HomeResponsavel({
    required this.responsavelId,
    required this.nomeResponsavel,
    required this.notificacoesNaoLidas,
    this.criancas = const [],
  });

  final String responsavelId;

  final String nomeResponsavel;

  final int notificacoesNaoLidas;

  // crianças do responsável (cards da Home)
  final List<CriancaHome> criancas;

  String get primeiroNome {
    final partes = nomeResponsavel.trim().split(RegExp(r'\s+'));
    return partes.first;
  }

  factory HomeResponsavel.fromJson(Map<String, dynamic> json) {
    final responsavel =
        json['responsavel'] as Map<String, dynamic>? ?? const {};
    final criancas = json['criancas'] as List<dynamic>? ?? const [];
    return HomeResponsavel(
      responsavelId: responsavel['id'] as String? ?? '',
      nomeResponsavel: responsavel['nome'] as String? ?? '',
      notificacoesNaoLidas:
          (json['notificacoesNaoLidas'] as num?)?.toInt() ?? 0,
      criancas: [
        for (final c in criancas)
          if (c is Map<String, dynamic>) CriancaHome.fromJson(c),
      ],
    );
  }
}

/// Espelha `CriancaResumoHomeDto` do backend
class CriancaHome {
  const CriancaHome({
    required this.id,
    required this.nomeCompleto,
    this.dataNascimento,
  });

  final String id;
  final String nomeCompleto;
  final DateTime? dataNascimento;

  String get primeiroNome {
    final partes = nomeCompleto.trim().split(RegExp(r'\s+'));
    return partes.first;
  }

  // "5a" para um ano ou mais, "8m" para menos de um ano
  String? idadeCurta([DateTime? agora]) {
    final nascimento = dataNascimento;
    if (nascimento == null) return null;
    final hoje = agora ?? DateTime.now();
    var meses = (hoje.year - nascimento.year) * 12 + hoje.month - nascimento.month;
    if (hoje.day < nascimento.day) meses--;
    if (meses < 0) meses = 0;
    return meses < 12 ? '${meses}m' : '${meses ~/ 12}a';
  }

  factory CriancaHome.fromJson(Map<String, dynamic> json) => CriancaHome(
    id: json['id'] as String? ?? '',
    nomeCompleto: json['nomeCompleto'] as String? ?? '',
    dataNascimento: DateTime.tryParse(json['dataNascimento'] as String? ?? ''),
  );
}
