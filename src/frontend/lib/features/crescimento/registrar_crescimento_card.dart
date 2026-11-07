import 'dart:async';

import 'package:forui/forui.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/crescimento_api.dart';
import '../../core/config/brand_colors.dart';
import '../../core/widgets/imuni_button.dart';
import '../../core/widgets/imuni_card.dart';

// Formulário de registro de medidas (RF-107), só para o profissional
class RegistrarCrescimentoCard extends StatefulWidget {
  const RegistrarCrescimentoCard({
    super.key,
    required this.api,
    required this.token,
    required this.criancaId,
    required this.aoRegistrar,
  });

  final CrescimentoApi api;
  final String token;
  final String criancaId;

  // chamado depois que a medição é salva, para recarregar o histórico
  final VoidCallback aoRegistrar;

  @override
  State<RegistrarCrescimentoCard> createState() => _RegistrarCrescimentoCardState();
}

class _RegistrarCrescimentoCardState extends State<RegistrarCrescimentoCard> {
  final _peso = TextEditingController();
  final _altura = TextEditingController();
  final _perimetro = TextEditingController();

  DateTime _data = DateTime.now();
  bool _salvando = false;
  String? _mensagem;
  bool _sucesso = false;

  @override
  void dispose() {
    _peso.dispose();
    _altura.dispose();
    _perimetro.dispose();
    super.dispose();
  }

  // aceita vírgula ou ponto
  double? _numero(String texto) => double.tryParse(texto.trim().replaceAll(',', '.'));

  // mesmos limites do back-end
  String? _validar(double? peso, double? altura, double? perimetro) {
    if (peso == null || peso < 0.3 || peso > 200) {
      return 'Informe um peso entre 0,3 e 200 kg.';
    }
    if (altura == null || altura < 20 || altura > 220) {
      return 'Informe uma altura entre 20 e 220 cm.';
    }
    if (perimetro == null || perimetro < 15 || perimetro > 70) {
      return 'Informe um perímetro cefálico entre 15 e 70 cm.';
    }
    if (_data.isAfter(DateTime.now())) {
      return 'A data da consulta não pode ser no futuro.';
    }
    return null;
  }

  String _mensagemDeErro(Object erro) {
    if (erro is ApiException) {
      switch (erro.errorCode) {
        case 'AUTORIZACAO_NAO_CONCEDIDA':
          return 'O responsável ainda não autorizou o acesso a esta criança.';
        case 'AUTORIZACAO_EXPIRADA':
          return 'A autorização de acesso a esta criança expirou.';
        case 'ACESSO_NEGADO':
          return 'Você não possui permissão para registrar dados desta criança.';
        case 'CRIANCA_NAO_ENCONTRADA':
          return 'Nenhuma criança foi encontrada para o identificador informado.';
      }
      if (erro.statusCode == 401) {
        return 'Sua sessão expirou. Entre novamente.';
      }
      if (erro.statusCode == 403) {
        return 'Somente o profissional de saúde pode registrar medidas.';
      }
      return erro.message;
    }
    if (erro is TimeoutException || erro is http.ClientException) {
      return 'Não foi possível conectar ao servidor. Verifique a conexão e tente novamente.';
    }
    return 'Não foi possível registrar as medidas. Tente novamente.';
  }

  Future<void> _escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (data != null && mounted) setState(() => _data = data);
  }

  Future<void> _salvar() async {
    if (_salvando) return;
    final peso = _numero(_peso.text);
    final altura = _numero(_altura.text);
    final perimetro = _numero(_perimetro.text);

    final erro = _validar(peso, altura, perimetro);
    if (erro != null) {
      setState(() {
        _mensagem = erro;
        _sucesso = false;
      });
      return;
    }

    setState(() {
      _salvando = true;
      _mensagem = null;
    });
    try {
      await widget.api.registrar(
        criancaId: widget.criancaId,
        token: widget.token,
        dataConsulta: _data,
        peso: peso!,
        altura: altura!,
        perimetroCefalico: perimetro!,
      );
      if (!mounted) return;
      _peso.clear();
      _altura.clear();
      _perimetro.clear();
      setState(() {
        _data = DateTime.now();
        _mensagem = 'Medidas registradas com sucesso.';
        _sucesso = true;
      });
      widget.aoRegistrar();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _mensagem = _mensagemDeErro(e);
        _sucesso = false;
      });
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final corMensagem = _sucesso ? ImuniColors.primary : Theme.of(context).colorScheme.error;

    return ImuniCard(
      titulo: 'Registrar novas medidas',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(width: 240, child: _campoData()),
              SizedBox(
                width: 240,
                child: FTextField(
                  control: FTextFieldControl.managed(controller: _peso),
                  label: const Text('Peso (kg)'),
                  hint: 'Ex: 12,4',
                  enabled: !_salvando,
                ),
              ),
              SizedBox(
                width: 240,
                child: FTextField(
                  control: FTextFieldControl.managed(controller: _altura),
                  label: const Text('Altura (cm)'),
                  hint: 'Ex: 87,5',
                  enabled: !_salvando,
                ),
              ),
              SizedBox(
                width: 240,
                child: FTextField(
                  control: FTextFieldControl.managed(controller: _perimetro),
                  label: const Text('Perímetro cefálico (cm)'),
                  hint: 'Ex: 47,4',
                  enabled: !_salvando,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ImuniButton(
            texto: _salvando ? 'Salvando…' : 'Registrar medidas',
            onPressed: _salvando ? null : _salvar,
          ),
          if (_mensagem != null) ...[
            const SizedBox(height: 12),
            Row(
              spacing: 8,
              children: [
                Icon(_sucesso ? Icons.check_circle_outline : Icons.error_outline, size: 18, color: corMensagem),
                Expanded(child: Text(_mensagem!, style: TextStyle(color: corMensagem))),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _campoData() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        const Text(
          'Data da consulta',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        InkWell(
          onTap: _salvando ? null : _escolherData,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: ImuniColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(child: Text(_formatar(_data))),
                const Icon(Icons.calendar_today_outlined, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

String _dois(int valor) => valor.toString().padLeft(2, '0');

String _formatar(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}/${d.year}';