enum CanalCampanha {
  todos,     
  email,     
  push;      

  String get rotulo => switch (this) {
    CanalCampanha.todos => 'App + E-mail',
    CanalCampanha.email => 'Somente E-mail',
    CanalCampanha.push  => 'Somente app',
  };

  int get valor => switch (this) {
    CanalCampanha.todos => 0, //   0 = Todos  (App + E-mail)
    CanalCampanha.email => 1, //   1 = Email  (Somente e-mail)
    CanalCampanha.push  => 2, //   2 = PushNotification (Somente app)
  };
}

class FaixaEtaria {
  const FaixaEtaria({required this.rotulo, required this.valor});

  final String rotulo;
  
  final String valor;

  static const List<FaixaEtaria> opcoes = [
    FaixaEtaria(rotulo: 'Todas as idades', valor: ''),
    FaixaEtaria(rotulo: '0 a 2 anos',      valor: '0-2'),
    FaixaEtaria(rotulo: '2 a 5 anos',      valor: '2-5'),
    FaixaEtaria(rotulo: '5 a 10 anos',     valor: '5-10'),
    FaixaEtaria(rotulo: '10 a 15 anos',    valor: '10-15'),
    ];
}

class AlertaCampanhaResponse {
  const AlertaCampanhaResponse({
    required this.id,
    required this.campanhaVacina,
    required this.faixaEtariaAlvo,
    required this.dataEnvio,
    required this.canal,
    required this.mensagem,
    required this.status,
    required this.unidadeSaudeNome,
    required this.responsaveisNotificadosCount,
  });

  final String id;
  final String campanhaVacina;
  final String faixaEtariaAlvo;
  final DateTime dataEnvio;
  final int canal;
  final String mensagem;
  final String status;
  final String unidadeSaudeNome;
  final int responsaveisNotificadosCount;

  factory AlertaCampanhaResponse.fromJson(Map<String, dynamic> json) =>
      AlertaCampanhaResponse(
        id: json['id'] as String,
        campanhaVacina: json['campanhaVacina'] as String,
        faixaEtariaAlvo: json['faixaEtariaAlvo'] as String? ?? '',
        dataEnvio: DateTime.parse(json['dataEnvio'] as String),
        canal: json['canal'] as int,
        mensagem: json['mensagem'] as String,
        status: json['status']?.toString() ?? '',
        unidadeSaudeNome: json['unidadeSaudeNome'] as String? ?? '',
        responsaveisNotificadosCount:
            json['responsaveisNotificadosCount'] as int? ?? 0,
      );
}
