import 'dart:async';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/autorizacao_api.dart';
import '../../core/api/vacinacao_api.dart';
import '../../core/layout/layout_base.dart';
import '../../core/models/autorizacao_models.dart';
import '../../core/models/profissional_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_button.dart';
import '../../core/widgets/imuni_card.dart';
import '../../core/widgets/status_autorizacao_badge.dart';
import '../crianca/dados_saude_crianca.dart';
import '../login/encerrar_sessao.dart';

/// Busca da criança por CPF e autorização de acesso aos dados dela (RF-111).
class AcessoCriancaScreen extends StatefulWidget {
  const AcessoCriancaScreen({
    super.key,
    required this.login,
    required this.cpf,
    this.api,
    this.vacinacaoApi,
    this.intervaloConsulta = const Duration(seconds: 5),
  });

  final LoginResponse login;

  final String cpf;

  final AutorizacaoApi? api;
  final VacinacaoApi? vacinacaoApi;
  final Duration intervaloConsulta;

  static Future<void> abrir(
    BuildContext context, {
    required LoginResponse login,
    required String cpf,
    bool substituir = false,
  }) async {
    final digitos = cpf.replaceAll(RegExp(r'\D'), '');
    if (digitos.length != 11) {
      showFToast(
        context: context,
        icon: const Icon(FLucideIcons.circleAlert),
        title: const Text('Atenção'),
        description: const Text('Informe os 11 dígitos do CPF da criança.'),
      );
      return;
    }

    final rota = MaterialPageRoute<void>(
      builder: (_) => AcessoCriancaScreen(login: login, cpf: digitos),
    );
    final navigator = Navigator.of(context);
    await (substituir ? navigator.pushReplacement(rota) : navigator.push(rota));
  }

  @override
  State<AcessoCriancaScreen> createState() => _AcessoCriancaScreenState();
}

class _AcessoCriancaScreenState extends State<AcessoCriancaScreen> {
  late final AutorizacaoApi _api;
  late final VacinacaoApi _vacinacaoApi;

  bool _buscando = true;
  String? _erroBusca;
  CriancaEncontrada? _crianca;

  String? _autorizacaoId;
  StatusAutorizacao? _status;
  DateTime? _prazoResposta;
  DateTime? _dataExpiracao;

  bool _solicitando = false;
  bool _consultando = false;

  Timer? _acompanhamento;

  Timer? _fimDoAcesso;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? AutorizacaoApi(token: widget.login.token);
    _vacinacaoApi =
        widget.vacinacaoApi ?? VacinacaoApi(token: widget.login.token);
    _buscar();
  }

  @override
  void dispose() {
    _pararTimers();
    _api.close();
    _vacinacaoApi.close();
    super.dispose();
  }

  Future<void> _buscar() async {
    _pararTimers();
    try {
      final crianca = await _api.buscarCrianca(widget.cpf);
      if (!mounted) return;

      final resumo = crianca.autorizacao;
      setState(() {
        _crianca = crianca;
        _erroBusca = null;
        _autorizacaoId = resumo?.id;
        _status = resumo?.status;
        _dataExpiracao = resumo?.dataExpiracao;
        _prazoResposta = null;
      });
      _agendar();

      if (resumo?.status == StatusAutorizacao.pendente) await _consultar();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _sessaoEncerrada();
        return;
      }
      setState(() => _erroBusca = _mensagem(e));
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _erroBusca = 'Não foi possível buscar a criança. Verifique sua conexão e busque novamente.',
      );
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _solicitar() async {
    final crianca = _crianca;
    if (crianca == null || _solicitando) return;

    setState(() => _solicitando = true);
    try {
      final autorizacao = await _api.solicitar(crianca.id);
      if (!mounted) return;
      _aplicar(autorizacao);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _sessaoEncerrada();
        return;
      }
      _toast(_mensagem(e));

      if (e.statusCode == 409) await _buscar();
    } catch (_) {
      if (!mounted) return;
      _toast('Não foi possível enviar a solicitação. Tente novamente.');
    } finally {
      if (mounted) setState(() => _solicitando = false);
    }
  }

  Future<void> _consultar() async {
    final crianca = _crianca;
    final autorizacaoId = _autorizacaoId;
    if (crianca == null || autorizacaoId == null || _consultando) return;

    _consultando = true;
    try {
      final autorizacao = await _api.consultar(crianca.id, autorizacaoId);
      if (!mounted) return;
      _aplicar(autorizacao);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _sessaoEncerrada();
        return;
      }
      _pararTimers();
      _toast(_mensagem(e));
    } catch (_) {
    } finally {
      _consultando = false;
    }
  }

  void _aplicar(AutorizacaoAcesso autorizacao) {
    final acabouDeLiberar =
        _status == StatusAutorizacao.pendente &&
        autorizacao.status == StatusAutorizacao.aprovado;

    setState(() {
      _autorizacaoId = autorizacao.id;
      _status = autorizacao.status;
      _prazoResposta = autorizacao.prazoResposta;
      _dataExpiracao = autorizacao.dataExpiracao;
    });
    _agendar();

    if (acabouDeLiberar) {
      showFToast(
        context: context,
        icon: const Icon(FLucideIcons.circleCheck),
        title: const Text('Acesso liberado'),
        description: Text(
          'O responsável aprovou o pedido. Os dados de saúde de '
          '${_crianca?.nomeCompleto ?? 'da criança'} já estão nesta tela.',
        ),
      );
    }
  }

  void _agendar() {
    if (_status == StatusAutorizacao.pendente) {
      _acompanhamento ??= Timer.periodic(
        widget.intervaloConsulta,
        (_) => _consultar(),
      );
    } else {
      _acompanhamento?.cancel();
      _acompanhamento = null;
    }

    _fimDoAcesso?.cancel();
    _fimDoAcesso = null;
    final fim = _dataExpiracao;
    if (_status == StatusAutorizacao.aprovado && fim != null) {
      final restante = fim.difference(DateTime.now());
      _fimDoAcesso = Timer(
        restante.isNegative
            ? Duration.zero
            : restante + const Duration(seconds: 1),
        _consultar,
      );
    }
  }

  void _pararTimers() {
    _acompanhamento?.cancel();
    _acompanhamento = null;
    _fimDoAcesso?.cancel();
    _fimDoAcesso = null;
  }

  Future<void> _sessaoEncerrada() async {
    _toast('Sua sessão expirou. Entre novamente.');
    await _sair();
  }

  Future<void> _sair() async {
    _pararTimers();
    await encerrarSessao(Navigator.of(context));
  }

  String _mensagem(ApiException e) => switch (e.errorCode) {
    'CPF_INVALIDO' => 'CPF inválido. Confira os 11 dígitos e busque novamente.',
    'CRIANCA_NAO_ENCONTRADA' => 'Nenhuma criança cadastrada com este CPF.',
    'LIMITE_DE_BUSCAS_EXCEDIDO' =>
      'Muitas buscas em pouco tempo. Aguarde um minuto e tente novamente.',
    'SOLICITACAO_PENDENTE' =>
      'Já existe uma solicitação aguardando a resposta do responsável.',
    'ACESSO_JA_CONCEDIDO' =>
      'Seu acesso a esta criança já foi aprovado e ainda está válido.',
    _ => e.message,
  };

  void _toast(String message) {
    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleAlert),
      title: const Text('Atenção'),
      description: Text(message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final claims = ClaimsProfissional.fromToken(widget.login.token);
    final crianca = _crianca;

    return LayoutBase(
      nomeUsuario: claims?.nome ?? 'Profissional',
      aoBuscar: (cpf) => AcessoCriancaScreen.abrir(
        context,
        login: widget.login,
        cpf: cpf,
        substituir: true,
      ),
      aoAbrirPerfil: () {},
      aoSair: _sair,
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Voltar ao painel'),
          ),
          if (_buscando)
            const ImuniCard(
              child: Row(
                spacing: 12,
                children: [
                  SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  Text('Buscando a criança…'),
                ],
              ),
            )
          else if (_erroBusca != null)
            ImuniCard(titulo: 'Busca por CPF', child: Text(_erroBusca!))
          else if (crianca != null) ...[
            _cardCrianca(crianca),
            _cardAcesso(),
            if (_status == StatusAutorizacao.aprovado)
              DadosSaudeCrianca(
                key: ValueKey('dados-${crianca.id}'),
                login: widget.login,
                criancaId: crianca.id,
                nomeCrianca: crianca.nomeCompleto,
                acessoAte: _dataExpiracao,
                vacinacaoApi: _vacinacaoApi,
                aoSessaoExpirada: _sessaoEncerrada,
                aoPerderAcesso: _buscar,
              ),
          ],
        ],
      ),
    );
  }

  Widget _cardCrianca(CriancaEncontrada crianca) {
    final responsaveis = crianca.responsaveis;
    return ImuniCard(
      titulo: crianca.nomeCompleto,
      child: Column(
        spacing: 6,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nascimento: ${_data(crianca.dataNascimento)} (${_idade(crianca.dataNascimento)})',
          ),
          if (responsaveis.isNotEmpty)
            Text(
              '${responsaveis.length == 1 ? 'Responsável' : 'Responsáveis'}: ${responsaveis.join(', ')}',
            ),
        ],
      ),
    );
  }

  Widget _cardAcesso() {
    final status = _status;
    final podeSolicitar =
        status != StatusAutorizacao.pendente &&
        status != StatusAutorizacao.aprovado;

    return ImuniCard(
      titulo: 'Acesso aos dados de saúde',
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (status != null) StatusAutorizacaoBadge(status: status),
          Text(_explicacao(status)),
          if (status == StatusAutorizacao.pendente)
            const Row(
              spacing: 8,
              children: [
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                Text('Aguardando a resposta do responsável…'),
              ],
            ),
          if (podeSolicitar)
            ImuniButton(
              texto: _solicitando
                  ? 'Enviando…'
                  : status == null
                  ? 'Solicitar acesso'
                  : 'Solicitar novamente',
              onPressed: _solicitando ? null : _solicitar,
            ),
        ],
      ),
    );
  }

  String _explicacao(StatusAutorizacao? status) {
    final prazo = _prazoResposta;
    final fim = _dataExpiracao;
    return switch (status) {
      null =>
        'Para ver e registrar os dados de saúde desta criança, peça autorização ao responsável. '
            'O pedido chega no aplicativo e pode ser respondido em até 2 horas.',
      StatusAutorizacao.pendente =>
        'Pedido enviado ao responsável${prazo != null ? ', que pode responder até ${_hora(prazo)}' : ''}. '
            'Esta tela é atualizada sozinha quando houver resposta.',
      StatusAutorizacao.aprovado =>
        'Acesso liberado${fim != null ? ' até ${_hora(fim)}' : ''}. '
            'Depois desse horário é preciso solicitar novamente.',
      StatusAutorizacao.negado =>
        'O responsável negou o acesso. Você pode fazer uma nova solicitação.',
      StatusAutorizacao.expirado =>
        fim != null
            ? 'O acesso liberado terminou às ${_hora(fim)}. Solicite novamente para continuar.'
            : 'O responsável não respondeu dentro de 2 horas. Você pode fazer uma nova solicitação.',
    };
  }
}

String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');

String _hora(DateTime instante) {
  final local = instante.toLocal();
  return '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
}

String _data(DateTime data) =>
    '${_doisDigitos(data.day)}/${_doisDigitos(data.month)}/${data.year}';

String _idade(DateTime nascimento) {
  final hoje = DateTime.now();
  var meses =
      (hoje.year - nascimento.year) * 12 + hoje.month - nascimento.month;
  if (hoje.day < nascimento.day) meses--;
  if (meses < 1) return 'menos de 1 mês';

  String contar(int n, String singular, String plural) =>
      '$n ${n == 1 ? singular : plural}';
  final anos = meses ~/ 12;
  final resto = meses % 12;
  if (anos == 0) return contar(resto, 'mês', 'meses');
  if (resto == 0) return contar(anos, 'ano', 'anos');
  return '${contar(anos, 'ano', 'anos')} e ${contar(resto, 'mês', 'meses')}';
}
