import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/acesso_negado.dart';
import '../../core/api/api_exception.dart';
import '../../core/config/brand_colors.dart';
import '../../core/models/profissional_models.dart';
import '../../core/session/app_session.dart';
import '../../core/widgets/imuni_card.dart';
import 'anexos_api.dart';
import 'anexos_models.dart';
import 'anexos_web_helper_stub.dart'
    if (dart.library.js_interop) 'anexos_web_helper.dart';

/// Anexos da criança (RF-112).
class AnexosScreen extends StatefulWidget {
  const AnexosScreen({
    super.key,
    required this.criancaId,
    required this.login,
    this.nomeCrianca,
  });

  final String criancaId;
  final LoginResponse login;
  final String? nomeCrianca;

  @override
  State<AnexosScreen> createState() => _AnexosScreenState();
}

class _AnexosScreenState extends State<AnexosScreen> {
  late final AnexosApi _api;

  Uint8List? _arquivoSelecionado;
  String? _nomeArquivoSelecionado;
  String? _tipoConteudoSelecionado;

  final TextEditingController _descricaoController = TextEditingController();

  List<AnexoModel> _anexos = [];
  bool _carregando = true;
  bool _enviando = false;
  String? _erro;
  String? _anexoExcluindoId;

  bool _acessoConfirmado = false;

  String? _semAcesso;

  @override
  void initState() {
    super.initState();

    if (AppSession.valida(widget.login)) {
      _api = AnexosApi(token: widget.login.token);
      _carregarAnexos();
    } else {
      _carregando = false;
      _erro = 'Sua sessão expirou. Faça login novamente.';
    }
  }

  @override
  void dispose() {
    _descricaoController.dispose();

    if (AppSession.valida(widget.login)) {
      _api.close();
    }

    super.dispose();
  }

  Future<void> _selecionarArquivo() async {
    final arquivo = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (arquivo == null) {
      return;
    }

    final tamanho = arquivo.lengthSync() ?? await arquivo.length();

    if (tamanho == null) {
      _mostrarMensagem('Não foi possível verificar o tamanho do arquivo.');
      return;
    }

    const tamanhoMaximo = 10 * 1024 * 1024;

    if (tamanho > tamanhoMaximo) {
      _mostrarMensagem('O arquivo deve ter no máximo 10 MB.');
      return;
    }

    final extensao = arquivo.extension?.toLowerCase();

    final tiposConteudo = {
      'pdf': 'application/pdf',
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
    };

    final tipoConteudo = tiposConteudo[extensao];

    if (tipoConteudo == null) {
      _mostrarMensagem('Formato de arquivo não permitido.');
      return;
    }

    final bytes = await arquivo.readAsBytes();

    if (!mounted) return;

    setState(() {
      _arquivoSelecionado = bytes;
      _nomeArquivoSelecionado = arquivo.name;
      _tipoConteudoSelecionado = tipoConteudo;
    });
  }

  Future<void> _enviarArquivo() async {
    if (_arquivoSelecionado == null ||
        _nomeArquivoSelecionado == null ||
        _tipoConteudoSelecionado == null) {
      _mostrarMensagem('Selecione um arquivo antes de enviar.');
      return;
    }

    setState(() {
      _enviando = true;
    });

    try {
      await _api.enviar(
        criancaId: widget.criancaId,
        arquivo: _arquivoSelecionado!,
        nomeArquivo: _nomeArquivoSelecionado!,
        tipoConteudo: _tipoConteudoSelecionado!,
        descricaoAnexo: _descricaoController.text,
      );

      if (!mounted) return;

      setState(() {
        _arquivoSelecionado = null;
        _nomeArquivoSelecionado = null;
        _tipoConteudoSelecionado = null;
        _descricaoController.clear();
      });

      _mostrarMensagem('Documento enviado com sucesso.');

      await _carregarAnexos();
    } on ApiException catch (e) {
      if (!mounted) return;
      _tratarErro(e);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível enviar o documento.');
    } finally {
      if (mounted) {
        setState(() {
          _enviando = false;
        });
      }
    }
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  void _tratarErro(ApiException e) {
    if (e.ehAcessoNegado) {
      setState(() => _semAcesso = e.mensagemAcessoNegado);
      return;
    }
    _mostrarMensagem(e.message);
  }

  Future<void> _carregarAnexos() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final resultado = await _api.listar(widget.criancaId);

      if (!mounted) return;

      setState(() {
        _anexos = resultado;
        _carregando = false;
        _acessoConfirmado = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        if (e.ehAcessoNegado) {
          _semAcesso = e.mensagemAcessoNegado;
        } else {
          _erro = e.message;
        }
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _erro = 'Não foi possível carregar os anexos.';
        _carregando = false;
      });
    }
  }

  Future<void> _visualizarAnexo(AnexoModel anexo) async {
    try {
      final bytes = await _api.baixar(
        criancaId: widget.criancaId,
        anexoId: anexo.id,
      );

      if (!mounted) return;

      if (anexo.ehPdf) {
        abrirArquivoNoNavegador(bytes: bytes, tipoConteudo: anexo.tipoConteudo);
      } else if (anexo.ehImagem) {
        _abrirVisualizacaoImagem(bytes: bytes, nomeArquivo: anexo.nomeArquivo);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      _tratarErro(e);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível visualizar o documento.');
    }
  }

  Future<void> _baixarAnexo(AnexoModel anexo) async {
    try {
      final bytes = await _api.baixar(
        criancaId: widget.criancaId,
        anexoId: anexo.id,
      );

      if (!mounted) return;

      baixarArquivoNoNavegador(
        bytes: bytes,
        nomeArquivo: anexo.nomeArquivo,
        tipoConteudo: anexo.tipoConteudo,
      );

      _mostrarMensagem('Download iniciado.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _tratarErro(e);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível baixar o documento.');
    }
  }

  Future<void> _editarAnexo(AnexoModel anexo) async {
    final controller = TextEditingController(text: anexo.descricaoAnexo ?? '');

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Editar descrição'),
          content: TextField(
            controller: controller,
            maxLength: 200,
            decoration: const InputDecoration(
              labelText: 'Descrição do documento',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) {
      controller.dispose();
      return;
    }

    try {
      await _api.atualizar(
        criancaId: widget.criancaId,
        anexoId: anexo.id,
        nomeArquivo: anexo.nomeArquivo,
        descricaoAnexo: controller.text.trim(),
      );

      if (!mounted) return;

      _mostrarMensagem('Descrição atualizada com sucesso.');

      await _carregarAnexos();
    } on ApiException catch (e) {
      if (!mounted) return;
      _tratarErro(e);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível atualizar a descrição.');
    } finally {
      controller.dispose();
    }
  }

  Future<void> _excluirAnexo(AnexoModel anexo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir documento'),
          content: Text(
            'Tem certeza de que deseja excluir o documento '
            '"${anexo.nomeArquivo}"? Esta ação não poderá ser desfeita.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      _anexoExcluindoId = anexo.id;
    });

    try {
      await _api.excluir(criancaId: widget.criancaId, anexoId: anexo.id);

      if (!mounted) return;

      _mostrarMensagem('Documento excluído com sucesso.');

      await _carregarAnexos();
    } on ApiException catch (e) {
      if (!mounted) return;
      _tratarErro(e);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensagem('Não foi possível excluir o documento.');
    } finally {
      if (mounted) {
        setState(() {
          _anexoExcluindoId = null;
        });
      }
    }
  }

  void _abrirVisualizacaoImagem({
    required Uint8List bytes,
    required String nomeArquivo,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900, maxHeight: 700),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          nomeArquivo,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: InteractiveViewer(
                      child: Image.memory(bytes, fit: BoxFit.contain),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ImuniColors.background,
      appBar: AppBar(
        backgroundColor: ImuniColors.card,
        foregroundColor: ImuniColors.primaryDark,
        title: Text(
          widget.nomeCrianca == null
              ? 'Anexos da criança'
              : 'Anexos — ${widget.nomeCrianca}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _semAcesso != null
                  ? [_construirSemAcesso(_semAcesso!)]
                  : [
                      const ImuniCard(
                        titulo: 'Documentos e imagens',
                        child: Text(
                          'Gerencie os documentos associados à criança.',
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_acessoConfirmado) ...[
                        _construirAreaUpload(),
                        const SizedBox(height: 24),
                      ],
                      _construirListaAnexos(),
                    ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirSemAcesso(String mensagem) {
    return ImuniCard(
      titulo: 'Acesso não liberado',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(mensagem),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Voltar'),
          ),
        ],
      ),
    );
  }

  Widget _construirAreaUpload() {
    return ImuniCard(
      titulo: 'Adicionar documentos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selecione documentos em PDF, JPG ou PNG. '
            'O tamanho máximo permitido é 10 MB.',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _enviando ? null : _selecionarArquivo,
            icon: const Icon(Icons.upload_file),
            label: const Text('Selecionar arquivo'),
          ),
          if (_nomeArquivoSelecionado != null) ...[
            const SizedBox(height: 12),
            Text(
              'Arquivo selecionado: $_nomeArquivoSelecionado',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descricaoController,
              decoration: const InputDecoration(
                labelText: 'Descrição do documento (opcional)',
                border: OutlineInputBorder(),
              ),
              maxLength: 200,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _enviando ? null : _enviarArquivo,
              icon: _enviando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload),
              label: Text(_enviando ? 'Enviando...' : 'Enviar documento'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _construirListaAnexos() {
    return ImuniCard(
      titulo: 'Documentos anexados',
      child: _construirConteudoLista(),
    );
  }

  Widget _construirConteudoLista() {
    if (_carregando) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_erro != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_erro!),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _carregarAnexos,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      );
    }

    if (_anexos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text('Nenhum documento anexado.')),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _anexos.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final anexo = _anexos[index];
        return _construirCartaoAnexo(anexo);
      },
    );
  }

  Widget _construirCartaoAnexo(AnexoModel anexo) {
    final IconData icone;
    final Color corIcone;

    if (anexo.ehPdf) {
      icone = Icons.picture_as_pdf;
      corIcone = Colors.red;
    } else if (anexo.ehImagem) {
      icone = Icons.image;
      corIcone = ImuniColors.primary;
    } else {
      icone = Icons.insert_drive_file;
      corIcone = ImuniColors.textMuted;
    }

    final excluindo = _anexoExcluindoId == anexo.id;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ImuniColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ImuniColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 36, color: corIcone),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  anexo.nomeArquivo,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (anexo.descricaoAnexo != null &&
                    anexo.descricaoAnexo!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(anexo.descricaoAnexo!),
                ],
                const SizedBox(height: 8),
                Text(
                  '${anexo.tamanhoFormatado} • '
                  '${_formatarData(anexo.dataUpload)}',
                  style: TextStyle(fontSize: 12, color: ImuniColors.textMuted),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enviado por: ${anexo.enviadoPor}',
                  style: TextStyle(fontSize: 12, color: ImuniColors.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: excluindo
                          ? null
                          : () => _visualizarAnexo(anexo),
                      icon: const Icon(Icons.visibility),
                      label: const Text('Visualizar'),
                    ),
                    OutlinedButton.icon(
                      onPressed: excluindo ? null : () => _baixarAnexo(anexo),
                      icon: const Icon(Icons.download),
                      label: const Text('Baixar'),
                    ),
                    OutlinedButton.icon(
                      onPressed: excluindo ? null : () => _editarAnexo(anexo),
                      icon: const Icon(Icons.edit),
                      label: const Text('Editar descrição'),
                    ),
                    OutlinedButton.icon(
                      onPressed: excluindo ? null : () => _excluirAnexo(anexo),
                      icon: excluindo
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.delete_outline),
                      label: Text(excluindo ? 'Excluindo...' : 'Excluir'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatarData(DateTime data) {
    final dataLocal = data.toLocal();

    final dia = dataLocal.day.toString().padLeft(2, '0');
    final mes = dataLocal.month.toString().padLeft(2, '0');
    final ano = dataLocal.year;

    return '$dia/$mes/$ano';
  }
}
