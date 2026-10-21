import 'dart:async';
import 'dart:io';

/// Descoberta dinâmica do servidor ImuniKids na rede Wi-Fi local.
///
/// **Esquema de teste rápido (temporário, apenas desenvolvimento):**
/// 1. Lê os IPv4 privados das interfaces do aparelho via [NetworkInterface.list]
///    (a Wi-Fi, `wlan*`, tem prioridade).
/// 2. Varre cada sub-rede `/24` (hosts `.1`–`.254`) na porta [serverPort]
///    (5050), com [scanConcurrency] requisições simultâneas.
/// 3. Considera "servidor encontrado" o IP que responder à rota
///    `POST /api/v1/auth/responsavel/login` com status de contrato do backend
///    (400/401/403) — a rota vazia devolve `400 DADOS_INVALIDOS`; rota
///    inexistente devolve 404 (verificado contra o backend real).
/// 4. Devolve `http://<ip>:5050`, exibido na tela de login.
///
/// Nada é fixo: qualquer colega da equipe na mesma rede Wi-Fi do servidor roda
/// o app e ele encontra o backend sozinho. Não depende de `adb reverse` nem de
/// editar IP. Para forçar um endereço específico (CI, servidor remoto):
///
/// ```shell
/// flutter run --dart-define=IMUNIKIDS_API_URL=http://192.168.0.10:5050
/// ```
class ApiConfig {
  ApiConfig._();

  /// Porta publicada pelo Docker no host (`-p 5050:8080`).
  static const int serverPort = 5050;

  /// Rota usada como assinatura do servidor na varredura.
  static const String loginPath = '/api/v1/auth/responsavel/login';

  /// Override opcional da URL completa; quando definido, a varredura não roda.
  static const String environmentUrl = String.fromEnvironment('IMUNIKIDS_API_URL');

  /// Tempo máximo de conexão/resposta por host sondado.
  static const Duration probeTimeout = Duration(milliseconds: 400);

  /// Quantidade de hosts sondados simultaneamente durante a varredura.
  static const int scanConcurrency = 48;

  /// Descobre a URL base do servidor.
  ///
  /// Retorna `null` quando nada responde — nunca lança exceção de rede.
  static Future<String?> discoverBaseUrl() async {
    // Override explícito tem prioridade e dispensa a varredura.
    if (environmentUrl.isNotEmpty) return environmentUrl;

    for (final subrede in await _subredesWifi()) {
      final ip = await _varrerSubrede(subrede);
      if (ip != null) return 'http://$ip:$serverPort';
    }
    return null;
  }

  /// IPv4 privados do aparelho agrupados em sub-redes `/24`.
  ///
  /// Wi-Fi (`wlan*`) primeiro; em seguida qualquer outra interface com IPv4
  /// privado (RFC 1918), o que cobre emulador e variantes de nome no Android.
  /// Loopback e link-local já são excluídos pelo [NetworkInterface.list].
  static Future<List<String>> _subredesWifi() async {
    final List<NetworkInterface> interfaces;
    try {
      interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
        includeLinkLocal: false,
      );
    } catch (_) {
      return const [];
    }

    int peso(String nome) => nome.startsWith('wlan') ? 0 : 1;
    final ordenadas = [...interfaces]..sort((a, b) => peso(a.name).compareTo(peso(b.name)));

    final subredes = <String>[];
    for (final interface in ordenadas) {
      for (final endereco in interface.addresses) {
        final partes = endereco.address.split('.');
        if (partes.length != 4) continue;

        final a = int.tryParse(partes[0]);
        final b = int.tryParse(partes[1]);
        if (a == null || b == null) continue;

        final privado = a == 10 || (a == 172 && b >= 16 && b <= 31) || (a == 192 && b == 168);
        if (!privado) continue;

        final subrede = '${partes[0]}.${partes[1]}.${partes[2]}';
        if (!subredes.contains(subrede)) subredes.add(subrede);
      }
    }
    return subredes;
  }

  /// Varre os hosts `.1`–`.254` de [subrede] e devolve o primeiro que
  /// responder como o backend ImuniKids. Para assim que encontra.
  static Future<String?> _varrerSubrede(String subrede) async {
    final pendentes = List<int>.generate(254, (i) => i + 1);
    String? encontrado;

    Future<void> trabalhador() async {
      while (encontrado == null && pendentes.isNotEmpty) {
        final host = pendentes.removeLast();
        final ip = '$subrede.$host';
        if (await _sondaLogin(ip)) {
          encontrado ??= ip;
        }
      }
    }

    await Future.wait(List.generate(scanConcurrency, (_) => trabalhador()));
    return encontrado;
  }

  /// Sonda `POST /api/v1/auth/responsavel/login` em `http://[ip]:5050`.
  ///
  /// Corpo vazio: o backend responde 400 (DADOS_INVALIDOS) quando a rota
  /// existe; 401/403 também são aceitos por robustez. Um 404 (ou qualquer
  /// outro status/erro de conexão) indica que não é o nosso servidor.
  static Future<bool> _sondaLogin(String ip) async {
    final client = HttpClient()..connectionTimeout = probeTimeout;
    try {
      final request = await client
          .postUrl(Uri.parse('http://$ip:$serverPort$loginPath'))
          .timeout(probeTimeout);
      request.headers.contentType = ContentType.json;
      request.write('{"email":"","senha":""}');

      final response = await request.close().timeout(probeTimeout);
      await response.drain<void>().timeout(probeTimeout);

      return response.statusCode == 400 || response.statusCode == 401 || response.statusCode == 403;
    } catch (_) {
      // Host inativo, filtrado ou fora da rede: conexão recusada/timeout.
      return false;
    } finally {
      // Libera recursos e derruba conexões pendentes da sonda.
      client.close(force: true);
    }
  }
}
