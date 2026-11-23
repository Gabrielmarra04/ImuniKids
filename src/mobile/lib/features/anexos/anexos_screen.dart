import 'package:material_ui/material_ui.dart';
import 'package:public_file_saver/public_file_saver.dart';

import '../../core/api/anexo_api.dart';
import '../../core/api/api_exception.dart';
import '../../core/models/anexo_models.dart';
import 'anexo_selecao_arquivo.dart';
import '../perfil/perfil_screen.dart';

class AnexosScreen extends StatefulWidget {
  const AnexosScreen({
    super.key,
    required this.token,
    required this.criancaId,
    this.nomeCrianca,
    this.resolverServidor = PerfilScreen.resolverServidorPadrao,
  });

  final String token;
  final String criancaId;
  final String? nomeCrianca;
  final Future<String?> Function() resolverServidor;

  @override
  State<AnexosScreen> createState() => _AnexosScreenState();
}

class _AnexosScreenState extends State<AnexosScreen> {
  AnexoApi? _api;
  List<Anexo> _anexos = [];

  bool _carregando = true;
  bool _enviando = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarAnexos();
  }

  // CARREGAR ANEXOS
  Future<void> _carregarAnexos() async {
    if (!mounted) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final servidor = await widget.resolverServidor();

      if (servidor == null || servidor.isEmpty) {
        throw Exception('Servidor não encontrado.');
      }

      _api?.close();

      _api = AnexoApi(
        baseUrl: servidor,
        token: widget.token,
        aoSessaoExpirada: () {},
      );

      final resultado = await _api!.listar(widget.criancaId);

      if (!mounted) return;

      setState(() {
        _anexos = resultado;
        _carregando = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _erro = e.message;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erro = 'Não foi possível carregar os anexos.';
        _carregando = false;
      });
    }
  }

  // SELECIONAR E ENVIAR ANEXO
  Future<void> _selecionarEEnviar() async {
    try {
      final arquivo = await AnexoSelecaoArquivo.selecionar();

      if (arquivo == null || !mounted) return;

      final descricao = await showDialog<String>(
        context: context,
        builder: (context) =>
            _DialogoAdicionarAnexo(nomeArquivo: arquivo.nomeArquivo),
      );

      if (descricao == null || !mounted) return;

      if (_api == null) {
        throw Exception('Conexão com o servidor não disponível.');
      }

      setState(() {
        _enviando = true;
      });

      await _api!.enviar(
        widget.criancaId,
        bytes: arquivo.bytes,
        nomeArquivo: arquivo.nomeArquivo,
        tipoConteudo: arquivo.tipoConteudo,
        descricaoAnexo: descricao.isEmpty ? null : descricao,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Documento enviado com sucesso!')),
      );

      await _carregarAnexos();
    } on FormatException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível enviar o documento.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _enviando = false;
        });
      }
    }
  }

  // EDITAR NOME E DESCRIÇÃO
  Future<void> _editarAnexo(Anexo anexo) async {
    final resultado = await showDialog<_ResultadoEdicaoAnexo>(
      context: context,
      builder: (context) => _DialogoEditarAnexo(anexo: anexo),
    );

    if (resultado == null || !mounted) return;

    final novoNome = resultado.nome.trim();
    final novaDescricao = resultado.descricao.trim();

    if (novoNome.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O nome do documento não pode ficar vazio.'),
        ),
      );
      return;
    }

    try {
      if (_api == null) {
        throw Exception('Conexão com o servidor não disponível.');
      }

      await _api!.atualizar(
        widget.criancaId,
        anexo.id,
        nomeArquivo: novoNome,
        descricaoAnexo: novaDescricao.isEmpty ? null : novaDescricao,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Documento atualizado com sucesso!')),
      );

      await _carregarAnexos();
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível atualizar o documento.'),
        ),
      );
    }
  }

  // EXCLUIR ANEXO
  Future<void> _excluirAnexo(Anexo anexo) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir documento'),
          content: Text(
            'Deseja realmente excluir "${anexo.nomeArquivo}"? '
            'Essa ação não poderá ser desfeita.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmado != true || !mounted) return;

    try {
      if (_api == null) {
        throw Exception('Conexão com o servidor não disponível.');
      }

      await _api!.remover(widget.criancaId, anexo.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Documento excluído com sucesso!')),
      );

      await _carregarAnexos();
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível excluir o documento.')),
      );
    }
  }

  // BAIXAR ANEXO PARA O DISPOSITIVO
  Future<void> _baixarAnexo(Anexo anexo) async {
    try {
      if (_api == null) {
        throw Exception('Conexão com o servidor não disponível.');
      }

      setState(() {
        _enviando = true;
      });

      final resposta = await _api!.baixar(widget.criancaId, anexo.id);
      final bytes = resposta.bodyBytes;

      if (bytes.isEmpty) {
        throw Exception('O arquivo recebido está vazio.');
      }

      final arquivoSalvo = await PublicFileSaver().save(
        bytes: bytes,
        fileName: anexo.nomeArquivo,
        mimeType: anexo.tipoConteudo,
        useDialog: true,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            arquivoSalvo == null
                ? 'Download cancelado.'
                : 'Documento salvo com sucesso!',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível baixar o documento.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _enviando = false;
        });
      }
    }
  }

  // VISUALIZAR / BAIXAR CONTEÚDO DO ANEXO
  Future<void> _visualizarAnexo(Anexo anexo) async {
    try {
      if (_api == null) {
        throw Exception('Conexão com o servidor não disponível.');
      }

      setState(() {
        _enviando = true;
      });

      final resposta = await _api!.baixar(widget.criancaId, anexo.id);

      if (!mounted) return;

      final bytes = resposta.bodyBytes;

      if (bytes.isEmpty) {
        throw Exception('O arquivo recebido está vazio.');
      }

      if (anexo.tipoConteudo.startsWith('image/')) {
        await showDialog<void>(
          context: context,
          builder: (context) {
            return Dialog(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            anexo.nomeArquivo,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: InteractiveViewer(
                        child: Image.memory(
                          bytes,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Text(
                                'Não foi possível exibir esta imagem.',
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      } else if (anexo.tipoConteudo == 'application/pdf') {
        await showDialog<void>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Documento PDF'),
              content: Text(
                'O PDF "${anexo.nomeArquivo}" foi recebido, '
                'mas o aplicativo ainda não possui um visualizador de PDF.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Fechar'),
                ),
              ],
            );
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Formato de arquivo não suportado para visualização.',
            ),
          ),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível baixar ou visualizar o documento.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _enviando = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _api?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Documentos e anexos')),
      body: SafeArea(child: _buildConteudo()),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _enviando ? null : _selecionarEEnviar,
        icon: _enviando
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.upload_file),
        label: Text(_enviando ? 'Aguarde...' : 'Adicionar documento'),
      ),
    );
  }

  // CONTEÚDO PRINCIPAL
  Widget _buildConteudo() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erro != null) {
      return _buildErro();
    }

    if (_anexos.isEmpty) {
      return _buildVazio();
    }

    return _buildLista();
  }

  // ERRO
  Widget _buildErro() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            Text(_erro!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _carregarAnexos,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  // ESTADO VAZIO
  Widget _buildVazio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.folder_open_outlined, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Nenhum documento encontrado',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Os documentos e anexos da criança aparecerão aqui.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // LISTAGEM
  Widget _buildLista() {
    return RefreshIndicator(
      onRefresh: _carregarAnexos,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _anexos.length,
        itemBuilder: (context, index) {
          final anexo = _anexos[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(_iconeArquivo(anexo.tipoConteudo)),
              title: Text(anexo.nomeArquivo),
              subtitle: Text(
                [
                  anexo.tamanhoFormatado,
                  if (anexo.descricaoAnexo != null &&
                      anexo.descricaoAnexo!.isNotEmpty)
                    anexo.descricaoAnexo!,
                ].join(' • '),
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (opcao) {
                  if (opcao == 'visualizar') {
                    _visualizarAnexo(anexo);
                  } else if (opcao == 'baixar') {
                    _baixarAnexo(anexo);
                  } else if (opcao == 'editar') {
                    _editarAnexo(anexo);
                  } else if (opcao == 'excluir') {
                    _excluirAnexo(anexo);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem<String>(
                    value: 'visualizar',
                    child: Row(
                      children: [
                        Icon(Icons.visibility_outlined),
                        SizedBox(width: 8),
                        Text('Visualizar'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'baixar',
                    child: Row(
                      children: [
                        Icon(Icons.download_outlined),
                        SizedBox(width: 8),
                        Text('Baixar'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'editar',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 8),
                        Text('Editar'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<String>(
                    value: 'excluir',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline),
                        SizedBox(width: 8),
                        Text('Excluir'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ÍCONE DO ARQUIVO
  IconData _iconeArquivo(String tipoConteudo) {
    if (tipoConteudo.contains('pdf')) {
      return Icons.picture_as_pdf_outlined;
    }

    if (tipoConteudo.contains('image')) {
      return Icons.image_outlined;
    }

    return Icons.insert_drive_file_outlined;
  }
}

/// Dialogo de adicionar anexo. Os controllers pertencem ao ciclo de vida
/// do próprio diálogo e são descartados quando ele é removido da árvore.
class _DialogoAdicionarAnexo extends StatefulWidget {
  const _DialogoAdicionarAnexo({required this.nomeArquivo});

  final String nomeArquivo;

  @override
  State<_DialogoAdicionarAnexo> createState() => _DialogoAdicionarAnexoState();
}

class _DialogoAdicionarAnexoState extends State<_DialogoAdicionarAnexo> {
  late final TextEditingController _descricaoController;

  @override
  void initState() {
    super.initState();
    _descricaoController = TextEditingController();
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Adicionar documento'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.nomeArquivo,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descricaoController,
            maxLength: 200,
            decoration: const InputDecoration(
              labelText: 'Descrição (opcional)',
              hintText: 'Ex.: Carteira de vacinação',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () =>
              Navigator.pop(context, _descricaoController.text.trim()),
          child: const Text('Enviar'),
        ),
      ],
    );
  }
}

class _ResultadoEdicaoAnexo {
  const _ResultadoEdicaoAnexo({required this.nome, required this.descricao});

  final String nome;
  final String descricao;
}

/// Dialogo de edição com controllers gerenciados e descartados pelo State.
class _DialogoEditarAnexo extends StatefulWidget {
  const _DialogoEditarAnexo({required this.anexo});

  final Anexo anexo;

  @override
  State<_DialogoEditarAnexo> createState() => _DialogoEditarAnexoState();
}

class _DialogoEditarAnexoState extends State<_DialogoEditarAnexo> {
  late final TextEditingController _nomeController;
  late final TextEditingController _descricaoController;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.anexo.nomeArquivo);
    _descricaoController = TextEditingController(
      text: widget.anexo.descricaoAnexo ?? '',
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar documento'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: 'Nome do documento'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descricaoController,
              maxLength: 200,
              decoration: const InputDecoration(labelText: 'Descrição'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(
            context,
            _ResultadoEdicaoAnexo(
              nome: _nomeController.text.trim(),
              descricao: _descricaoController.text.trim(),
            ),
          ),
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
