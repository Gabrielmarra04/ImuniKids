import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/notificacao_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/notificacao_models.dart';
import '../../core/session/app_session.dart';
import '../login/login_screen.dart';
import '../perfil/perfil_screen.dart';


// lista as notificações (vacina atrasada, lembrete, campanha e pedidos de
// acesso) e permite responder aos pedidos de acesso (aprovar/negar).
class NotificacoesScreen extends StatefulWidget {
  const NotificacoesScreen({
    super.key,
    required this.token,
    required this.responsavelId,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
    this.criarApi = _criarApiPadrao,
  });

  
  final String token;

  // Id do responsável (vem do `GET /home`), usado para achar a autorização.
  final String responsavelId;

  final Future<String?> Function() resolverServidor;

  final NotificacaoApi Function(String baseUrl, String token) criarApi;

  static NotificacaoApi _criarApiPadrao(String baseUrl, String token) =>
      NotificacaoApi(baseUrl: baseUrl, token: token);

  @override
  State<NotificacoesScreen> createState() => _NotificacoesScreenState();
}

class _NotificacoesScreenState extends State<NotificacoesScreen> {
  String? _servidor;
  List<Notificacao>? _notificacoes;
  String? _erro;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    final servidor = _servidor ?? await widget.resolverServidor();
    if (!mounted) return;

    if (servidor == null) {
      setState(() {
        _carregando = false;
        _erro = 'Servidor não encontrado. Verifique se o backend está em '
            'execução e se o aparelho está na mesma rede.';
      });
      return;
    }
    _servidor = servidor;

    final api = widget.criarApi(servidor, widget.token);
    try {
      final lista = await api.listar();
      if (!mounted) return;
      
      lista.sort((a, b) => b.data.compareTo(a.data));
      setState(() => _notificacoes = lista);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _sessaoExpirada();
        return;
      }
      setState(() => _erro = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _erro = 'Não foi possível conectar ao servidor.');
    } finally {
      api.close();
      if (mounted) setState(() => _carregando = false);
    }
  }

  
  Future<void> _marcarLida(Notificacao n) async {
    if (n.lida) return;
    final servidor = _servidor;
    if (servidor == null) return;

    final api = widget.criarApi(servidor, widget.token);
    try {
      await api.marcarLida(n.id);
      if (!mounted) return;
      setState(() {
        _notificacoes = [
          for (final x in _notificacoes ?? const <Notificacao>[])
            if (x.id == n.id)
              Notificacao(
                id: x.id,
                criancaId: x.criancaId,
                nomeCrianca: x.nomeCrianca,
                tipo: x.tipo,
                titulo: x.titulo,
                mensagem: x.mensagem,
                data: x.data,
                lida: true,
              )
            else
              x,
        ];
      });
    } on ApiException catch (e) {
      if (e.statusCode == 401 && mounted) await _sessaoExpirada();
    } catch (_) {
      
    } finally {
      api.close();
    }
  }

  
  Future<void> _abrirPedidoAcesso(Notificacao n) async {
    final servidor = _servidor;
    if (servidor == null) return;

    await _marcarLida(n);

    final api = widget.criarApi(servidor, widget.token);
    AutorizacaoPendente? pendente;
    try {
      pendente = await api.autorizacaoPendenteDaCrianca(
        responsavelId: widget.responsavelId,
        criancaId: n.criancaId,
      );
    } on ApiException catch (e) {
      if (e.statusCode == 401 && mounted) {
        await _sessaoExpirada();
        return;
      }
    } catch (_) {
      
    } finally {
      api.close();
    }

    if (!mounted) return;

    
    if (pendente == null) {
      showFToast(
        context: context,
        icon: const Icon(FLucideIcons.circleAlert),
        title: const Text('Pedido indisponível'),
        description: const Text(
          'Este pedido de acesso já foi respondido ou expirou.',
        ),
      );
      return;
    }

    final aprovar = await showFDialog<bool>(
      context: context,
      builder: (context, style, animation) => _PedidoAcessoDialog(
        style: style,
        animation: animation,
        notificacao: n,
      ),
    );

    if (aprovar == null || !mounted) return;

    await _responder(
      criancaId: pendente.criancaId,
      autorizacaoId: pendente.id,
      aprovar: aprovar,
    );
  }

  Future<void> _responder({
    required String criancaId,
    required String autorizacaoId,
    required bool aprovar,
  }) async {
    final servidor = _servidor;
    if (servidor == null) return;

    final api = widget.criarApi(servidor, widget.token);
    try {
      await api.responderAutorizacao(
        criancaId: criancaId,
        autorizacaoId: autorizacaoId,
        aprovar: aprovar,
      );
      if (!mounted) return;
      showFToast(
        context: context,
        icon: const Icon(FLucideIcons.circleCheck),
        title: Text(aprovar ? 'Acesso liberado' : 'Acesso negado'),
        description: Text(
          aprovar
              ? 'O profissional pode acessar os dados por 2 horas.'
              : 'O pedido de acesso foi recusado.',
        ),
      );
      await _carregar();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _sessaoExpirada();
        return;
      }
      showFToast(
        context: context,
        icon: const Icon(FLucideIcons.circleAlert),
        title: const Text('Não foi possível responder'),
        description: Text(e.message),
      );
    } catch (_) {
      if (!mounted) return;
      showFToast(
        context: context,
        icon: const Icon(FLucideIcons.circleAlert),
        title: const Text('Não foi possível responder'),
        description: const Text('Verifique sua conexão e tente novamente.'),
      );
    } finally {
      api.close();
    }
  }

  Future<void> _sessaoExpirada() async {
    final navigator = Navigator.of(context);
    showFToast(
      context: context,
      icon: const Icon(FLucideIcons.circleAlert),
      title: const Text('Sessão expirada'),
      description: const Text('Faça login novamente.'),
    );
    await AppSession.clear();
    await navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Notificações'),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).maybePop()),
        ],
      ),
      child: SafeArea(child: _conteudo(context)),
    );
  }

  Widget _conteudo(BuildContext context) {
    if (_carregando) {
      return const Center(child: FCircularProgress());
    }

    final lista = _notificacoes;
    if (lista == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(
                _erro ?? 'Não foi possível carregar as notificações.',
                textAlign: TextAlign.center,
              ),
              FButton(
                onPress: _carregar,
                variant: FButtonVariant.outline,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (lista.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Você não tem notificações no momento.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: lista.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _NotificacaoCard(
          notificacao: lista[i],
          aoTocar: () => lista[i].tipo.ehAutorizacao
              ? _abrirPedidoAcesso(lista[i])
              : _marcarLida(lista[i]),
        ),
      ),
    );
  }
}


class _NotificacaoCard extends StatelessWidget {
  const _NotificacaoCard({required this.notificacao, required this.aoTocar});

  final Notificacao notificacao;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final n = notificacao;

    final (icone, corIcone) = switch (n.tipo) {
      TipoNotificacao.vacinaAtrasada => (FLucideIcons.bell, ImuniColors.primary),
      TipoNotificacao.campanha => (FLucideIcons.bell, ImuniColors.primary),
      TipoNotificacao.autorizacaoAcesso => (FLucideIcons.share2, ImuniColors.primary),
      TipoNotificacao.desconhecido => (FLucideIcons.info, theme.colors.mutedForeground),
    };

    return GestureDetector(
      onTap: aoTocar,
      child: FCard(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Icon(icone, color: corIcone, size: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      n.titulo,
                      style: theme.typography.body.md.copyWith(
                        fontWeight: n.lida ? FontWeight.w500 : FontWeight.w700,
                        color: ImuniColors.primaryDark,
                      ),
                    ),
                    Text(
                      n.mensagem,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                    if (n.tipo.ehAutorizacao)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Toque para responder',
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              if (!n.lida)
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: const BoxDecoration(
                    color: ImuniColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}


class _PedidoAcessoDialog extends StatelessWidget {
  const _PedidoAcessoDialog({
    required this.style,
    required this.animation,
    required this.notificacao,
  });

  final FDialogStyle style;
  final Animation<double> animation;
  final Notificacao notificacao;

  @override
  Widget build(BuildContext context) {
    return FDialog(
      style: style,
      animation: animation,
      builder: (context, style) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text('Pedido de acesso', style: style.titleTextStyle),
            Text(notificacao.mensagem, style: style.bodyTextStyle),
            FButton(
              onPress: () => Navigator.of(context).pop(true),
              child: const Text('Permitir'),
            ),
            FButton(
              onPress: () => Navigator.of(context).pop(false),
              variant: FButtonVariant.outline,
              child: const Text('Não permitir'),
            ),
          ],
        ),
      ),
    );
  }
}
