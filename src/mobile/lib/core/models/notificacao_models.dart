/// Resposta do `GET /api/v1/responsavel/notificacoes`.
/// Espelha `NotificacaoResponseDto` do backend.
library;

/// Tipo da notificação (enum `TipoNotificacao` do backend):
/// VacinaAtrasada = 0, Campanha = 1, AutorizacaoAcesso = 2.
enum TipoNotificacao {
  vacinaAtrasada,
  campanha,
  autorizacaoAcesso,
  desconhecido;

  static TipoNotificacao fromJson(Object? valor) {
    if (valor is num) {
      return switch (valor.toInt()) {
        0 => TipoNotificacao.vacinaAtrasada,
        1 => TipoNotificacao.campanha,
        2 => TipoNotificacao.autorizacaoAcesso,
        _ => TipoNotificacao.desconhecido,
      };
    }
    if (valor is String) {
      return switch (valor.toLowerCase()) {
        'vacinaatrasada' => TipoNotificacao.vacinaAtrasada,
        'campanha' => TipoNotificacao.campanha,
        'autorizacaoacesso' => TipoNotificacao.autorizacaoAcesso,
        _ => TipoNotificacao.desconhecido,
      };
    }
    return TipoNotificacao.desconhecido;
  }

  bool get ehAutorizacao => this == TipoNotificacao.autorizacaoAcesso;
}

class Notificacao {
  const Notificacao({
    required this.id,
    required this.criancaId,
    required this.nomeCrianca,
    required this.tipo,
    required this.titulo,
    required this.mensagem,
    required this.data,
    required this.lida,
  });

  final String id;
  final String criancaId;
  final String nomeCrianca;
  final TipoNotificacao tipo;
  final String titulo;
  final String mensagem;
  final DateTime data;
  final bool lida;

  factory Notificacao.fromJson(Map<String, dynamic> json) => Notificacao(
    id: json['id'] as String? ?? '',
    criancaId: json['criancaId'] as String? ?? '',
    nomeCrianca: json['nomeCrianca'] as String? ?? '',
    tipo: TipoNotificacao.fromJson(json['tipo']),
    titulo: json['titulo'] as String? ?? '',
    mensagem: json['mensagem'] as String? ?? '',
    data: DateTime.tryParse(json['data'] as String? ?? '')?.toLocal() ??
        DateTime.now(),
    lida: json['lida'] as bool? ?? false,
  );
}

/// Uma solicitação de acesso vinda de
/// `GET /api/v1/responsavel/{id}/autorizacao`.
class AutorizacaoPendente {
  const AutorizacaoPendente({
    required this.id,
    required this.criancaId,
    required this.status,
  });

  final String id;
  final String criancaId;
  final String status;

  factory AutorizacaoPendente.fromJson(Map<String, dynamic> json) =>
      AutorizacaoPendente(
        id: json['id'] as String? ?? '',
        criancaId: json['criancaId'] as String? ?? '',
        status: json['status'] as String? ?? '',
      );
}
