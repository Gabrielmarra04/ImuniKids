import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:public_file_saver/public_file_saver.dart';

import '../../core/api/anexo_api.dart';
import '../../core/api/api_exception.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/historico_models.dart';
import '../perfil/perfil_screen.dart';
import 'historico_comum.dart';

typedef SalvarAnexoDaConsulta = Future<bool> Function(AnexoDaConsulta anexo);

const _fundoSuave = Color(0xFFF4F7F7);
const _fundoDoIcone = Color(0xFFE5F0F0);
const _textoDeAlerta = Color(0xFF8A4B08);

/// RF-119: resumo de uma consulta do histórico
class HistoricoDetalheScreen extends StatefulWidget {
  const HistoricoDetalheScreen({
    super.key,
    required this.consulta,
    required this.nomeCrianca,
    required this.token,
    required this.criancaId,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
    this.salvarAnexo,
  });

  final ConsultaHistorico consulta;

  final String nomeCrianca;

  final String token;
  final String criancaId;
  final Future<String?> Function() resolverServidor;
  final SalvarAnexoDaConsulta? salvarAnexo;

  @override
  State<HistoricoDetalheScreen> createState() => _HistoricoDetalheScreenState();
}

class _HistoricoDetalheScreenState extends State<HistoricoDetalheScreen> {
  String? _baixandoId;

  Future<bool> _salvarPadrao(AnexoDaConsulta anexo) async {
    final servidor = await widget.resolverServidor();
    if (servidor == null) {
      throw const ApiException(
        statusCode: 0,
        message: 'Servidor não encontrado. Verifique a conexão.',
      );
    }

    final api = AnexoApi(baseUrl: servidor, token: widget.token);
    try {
      final resposta = await api.baixar(widget.criancaId, anexo.id);
      final bytes = resposta.bodyBytes;
      if (bytes.isEmpty) {
        throw Exception('O arquivo recebido está vazio.');
      }

      final salvo = await PublicFileSaver().save(
        bytes: bytes,
        fileName: anexo.nomeArquivo,
        mimeType: anexo.tipoConteudo,
        useDialog: true,
      );
      return salvo != null;
    } finally {
      api.close();
    }
  }

  Future<void> _baixar(AnexoDaConsulta anexo) async {
    setState(() => _baixandoId = anexo.id);
    final mensageiro = ScaffoldMessenger.of(context);

    try {
      final salvar = widget.salvarAnexo ?? _salvarPadrao;
      final salvo = await salvar(anexo);
      mensageiro.showSnackBar(
        SnackBar(
          content: Text(
            salvo ? 'Documento salvo com sucesso!' : 'Download cancelado.',
          ),
        ),
      );
    } on ApiException catch (e) {
      mensageiro.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      mensageiro.showSnackBar(
        const SnackBar(content: Text('Não foi possível baixar o documento.')),
      );
    } finally {
      if (mounted) setState(() => _baixandoId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final consulta = widget.consulta;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F8),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, size: 22),
                label: const Text('Histórico'),
                style: TextButton.styleFrom(
                  foregroundColor: ImuniColors.primary,
                  minimumSize: const Size(44, 44),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    tituloDaConsulta(consulta),
                    style: theme.typography.display.sm.copyWith(
                      color: ImuniColors.primaryDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${widget.nomeCrianca} tinha '
                    '${idadePorExtenso(consulta.idadeMeses)}',
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _atendimento(context, consulta),
            if (consulta.vacinas.isNotEmpty) _vacinas(consulta.vacinas),
            if (consulta.crescimento != null)
              _crescimento(context, consulta.crescimento!),
            if (consulta.marcos.isNotEmpty) _marcos(context, consulta.marcos),
            if (consulta.anexos.isNotEmpty) _anexos(context, consulta.anexos),
          ],
        ),
      ),
    );
  }

  Widget _atendimento(BuildContext context, ConsultaHistorico consulta) {
    final cnes = consulta.cnes;
    return _Cartao(
      child: Column(
        spacing: 12,
        children: [
          _LinhaDoAtendimento(
            icone: FLucideIcons.stethoscope,
            rotulo: 'Profissional',
            valor: consulta.profissionalNome ?? 'Profissional não identificado',
          ),
          _LinhaDoAtendimento(
            icone: FLucideIcons.mapPin,
            rotulo: cnes == null
                ? 'Estabelecimento'
                : 'Estabelecimento · CNES $cnes',
            valor: consulta.estabelecimento ?? 'Unidade não informada',
          ),
        ],
      ),
    );
  }

  Widget _vacinas(List<VacinaDaConsulta> vacinas) => _Secao(
    icone: Icons.vaccines,
    titulo: 'Vacinas aplicadas',
    children: [
      for (final v in vacinas)
        _Bloco(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                v.vacina,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                [
                  if (v.dose.isNotEmpty) v.dose,
                  if (v.lote.isNotEmpty) 'Lote ${v.lote}',
                ].join(' · '),
                style: TextStyle(
                  fontSize: 13,
                  color: context.theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _crescimento(BuildContext context, CrescimentoDaConsulta c) {
    final imc = c.imc;
    Widget medidaEm(String rotulo, String valor) => Expanded(
      child: _Bloco(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(
              rotulo,
              style: TextStyle(
                fontSize: 12,
                color: context.theme.colors.mutedForeground,
              ),
            ),
            Text(
              valor,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );

    return _Secao(
      icone: Icons.show_chart,
      titulo: 'Crescimento',
      children: [
        Row(
          spacing: 8,
          children: [
            medidaEm('Peso', '${medida(c.peso)} kg'),
            medidaEm('Altura', '${medida(c.altura)} cm'),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            medidaEm(
              'IMC',
              imc == null ? '—' : imc.toStringAsFixed(1).replaceAll('.', ','),
            ),
            medidaEm('Perímetro cefálico', '${medida(c.perimetroCefalico)} cm'),
          ],
        ),
      ],
    );
  }

  Widget _marcos(BuildContext context, List<MarcoDaConsulta> marcos) => _Secao(
    icone: Icons.child_care,
    titulo: 'Marcos do desenvolvimento',
    children: [
      for (final m in marcos)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              '${m.faixaEtaria} · ${m.atingidos} de ${m.total} marcos atingidos',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            if (m.naoAtingidos.isNotEmpty)
              Text(
                'Não atingido: ${m.naoAtingidos.join(', ')}',
                style: const TextStyle(fontSize: 13, color: _textoDeAlerta),
              ),
            if (m.observacoes != null)
              _Bloco(
                child: Text(
                  'Observação: ${m.observacoes}',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
          ],
        ),
    ],
  );

  Widget _anexos(BuildContext context, List<AnexoDaConsulta> anexos) => _Secao(
    icone: Icons.attach_file,
    titulo: 'Anexos',
    children: [
      for (final a in anexos)
        _Bloco(
          padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      a.nomeArquivo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      a.descricaoAnexo ?? descricaoDoArquivo(a),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              _baixandoId == a.id
                  ? const SizedBox(
                      width: 44,
                      height: 44,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      tooltip: 'Baixar anexo',
                      onPressed: _baixandoId == null ? () => _baixar(a) : null,
                      icon: const Icon(
                        Icons.download,
                        color: ImuniColors.primary,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: ImuniColors.card,
                        minimumSize: const Size(44, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
            ],
          ),
        ),
    ],
  );
}

class _Cartao extends StatelessWidget {
  const _Cartao({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: ImuniColors.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: ImuniColors.border),
    ),
    child: child,
  );
}

class _Secao extends StatelessWidget {
  const _Secao({
    required this.icone,
    required this.titulo,
    required this.children,
  });

  final IconData icone;
  final String titulo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => _Cartao(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Row(
          spacing: 10,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: _fundoDoIcone,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icone, size: 19, color: ImuniColors.primary),
            ),
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ImuniColors.primaryDark,
              ),
            ),
          ],
        ),
        ...children,
      ],
    ),
  );
}

class _Bloco extends StatelessWidget {
  const _Bloco({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: _fundoSuave,
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}

class _LinhaDoAtendimento extends StatelessWidget {
  const _LinhaDoAtendimento({
    required this.icone,
    required this.rotulo,
    required this.valor,
  });

  final IconData icone;
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: _fundoDoIcone,
          shape: BoxShape.circle,
        ),
        child: Icon(icone, size: 18, color: ImuniColors.primary),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 1,
          children: [
            Text(
              rotulo,
              style: TextStyle(
                fontSize: 12,
                color: context.theme.colors.mutedForeground,
              ),
            ),
            Text(
              valor,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ],
  );
}
