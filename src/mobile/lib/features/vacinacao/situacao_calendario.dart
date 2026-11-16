import '../../core/config/calendario_vacinal.dart';
import '../../core/models/vacinacao_models.dart';

// aplicada = em dia, atrasada = passou da data, pendente = data ainda vai chegar
enum StatusDose { aplicada, atrasada, pendente }

class ItemCalendario {
  const ItemCalendario({
    required this.vacina,
    required this.dose,
    required this.previstaPara,
    required this.status,
    this.aplicadaEm,
  });

  final String vacina;
  final String dose;
  final DateTime previstaPara;
  final StatusDose status;
  final DateTime? aplicadaEm;
}

// soma meses sem estourar o dia (31/01 + 1 mês = 28 ou 29/02)
DateTime somarMeses(DateTime data, int meses) {
  final total = data.year * 12 + (data.month - 1) + meses;
  final ano = total ~/ 12;
  final mes = total % 12 + 1;
  final ultimoDia = DateTime(ano, mes + 1, 0).day;
  final dia = data.day > ultimoDia ? ultimoDia : data.day;
  return DateTime(ano, mes, dia);
}

// tira acento e deixa minúsculo, para comparar os nomes
String _normalizar(String texto) {
  const trocas = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a',
    'é': 'e', 'ê': 'e', 'í': 'i',
    'ó': 'o', 'ô': 'o', 'õ': 'o',
    'ú': 'u', 'ç': 'c', 'ª': 'a', 'º': 'o',
  };
  var r = texto.toLowerCase().trim();
  trocas.forEach((de, para) => r = r.replaceAll(de, para));
  // "dose unica" e "unica" são a mesma coisa
  return r.replaceAll('dose unica', 'unica');
}

// monta a lista do calendário da criança, na ordem das datas previstas
List<ItemCalendario> montarCalendario({
  required DateTime nascimento,
  required List<Vacinacao> historico,
  DateTime? hoje,
}) {
  final agora = hoje ?? DateTime.now();
  final dia = DateTime(agora.year, agora.month, agora.day);

  final itens = <ItemCalendario>[];
  for (final vacina in calendarioVacinal) {
    for (final dose in vacina.doses) {
      final prevista = somarMeses(nascimento, dose.idadeMeses);

      Vacinacao? aplicada;
      for (final v in historico) {
        if (_normalizar(v.vacina) == _normalizar(vacina.nome) &&
            _normalizar(v.dose) == _normalizar(dose.dose)) {
          aplicada = v;
          break;
        }
      }

      final StatusDose status;
      if (aplicada != null) {
        status = StatusDose.aplicada;
      } else if (prevista.isBefore(dia)) {
        status = StatusDose.atrasada;
      } else {
        status = StatusDose.pendente;
      }

      itens.add(ItemCalendario(
        vacina: vacina.nome,
        dose: dose.dose,
        previstaPara: prevista,
        status: status,
        aplicadaEm: aplicada?.dataAplicacao,
      ));
    }
  }

  // ordena pela data; se for a mesma data, mantém a ordem do calendário
  final ordem = {for (var i = 0; i < itens.length; i++) itens[i]: i};
  itens.sort((a, b) {
    final porData = a.previstaPara.compareTo(b.previstaPara);
    return porData != 0 ? porData : ordem[a]!.compareTo(ordem[b]!);
  });
  return itens;
}

// próxima dose = a primeira que ainda não foi aplicada
ItemCalendario? proximaDose(List<ItemCalendario> calendario) {
  for (final item in calendario) {
    if (item.status != StatusDose.aplicada) return item;
  }
  return null;
}