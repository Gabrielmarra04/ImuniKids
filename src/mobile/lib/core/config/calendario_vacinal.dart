// calendário nacional de vacinação da criança (Ministério da Saúde, 2026)
class DoseCalendario {
  const DoseCalendario(this.dose, this.idadeMeses);
  final String dose;
  final int idadeMeses; // idade recomendada, em meses
}

class VacinaCalendario {
  const VacinaCalendario(this.nome, this.doses);
  final String nome;
  final List<DoseCalendario> doses;
}

const calendarioVacinal = <VacinaCalendario>[
  VacinaCalendario('BCG', [DoseCalendario('Dose única', 0)]),
  VacinaCalendario('Hepatite B', [DoseCalendario('1ª dose', 0)]),
  VacinaCalendario('Penta (DTP+Hib+HB)', [
    DoseCalendario('1ª dose', 2),
    DoseCalendario('2ª dose', 4),
    DoseCalendario('3ª dose', 6),
  ]),
  VacinaCalendario('Poliomielite inativada (VIP)', [
    DoseCalendario('1ª dose', 2),
    DoseCalendario('2ª dose', 4),
    DoseCalendario('3ª dose', 6),
    DoseCalendario('1º reforço', 15),
    DoseCalendario('2º reforço', 48),
  ]),
  VacinaCalendario('Rotavírus humano', [
    DoseCalendario('1ª dose', 2),
    DoseCalendario('2ª dose', 4),
  ]),
  VacinaCalendario('Pneumocócica', [
    DoseCalendario('1ª dose', 2),
    DoseCalendario('2ª dose', 4),
    DoseCalendario('Reforço', 12),
  ]),
  VacinaCalendario('Meningocócica C', [
    DoseCalendario('1ª dose', 3),
    DoseCalendario('2ª dose', 5),
  ]),
  VacinaCalendario('Meningocócica ACWY', [DoseCalendario('Dose única', 12)]),
  VacinaCalendario('Influenza trivalente', [DoseCalendario('1ª dose', 6)]),
  VacinaCalendario('Covid-19', [
    DoseCalendario('1ª dose', 6),
    DoseCalendario('2ª dose', 7),
    DoseCalendario('3ª dose', 9),
  ]),
  VacinaCalendario('Febre amarela', [
    DoseCalendario('Dose única', 9),
    DoseCalendario('Reforço', 48),
  ]),
  VacinaCalendario('Tríplice viral (SCR)', [
    DoseCalendario('1ª dose', 12),
    DoseCalendario('2ª dose', 15),
  ]),
  VacinaCalendario('DTP', [
    DoseCalendario('1º reforço', 15),
    DoseCalendario('2º reforço', 48),
  ]),
  VacinaCalendario('Varicela', [
    DoseCalendario('1ª dose', 15),
    DoseCalendario('2ª dose', 48),
  ]),
  VacinaCalendario('Hepatite A', [DoseCalendario('Dose única', 15)]),
  VacinaCalendario('HPV4', [DoseCalendario('Dose única', 108)]),
];