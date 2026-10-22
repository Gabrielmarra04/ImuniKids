# 🤝 Contribuindo com o ImuniKids

Convenções deste repositório para manter o histórico organizado e legível.

## Mensagens de Commit

Padrão: **[Conventional Commits](https://www.conventionalcommits.org/)** em português do Brasil.

```
<tipo>(<escopo opcional>): <descrição no imperativo>
```

### Regras

1. **A descrição DEVE estar no modo imperativo (3ª pessoa do singular)** — nunca no infinitivo.
2. Linha de assunto com **no máximo 50 caracteres**.
3. Corpo opcional após uma linha em branco, com **no máximo 72 colunas** por linha.
4. Antes de commitar, revise com `git diff --cached` e `git diff`.

### ✅ Certo (imperativo) × ❌ Errado (infinitivo)

| ✅ Certo | ❌ Errado |
| :--- | :--- |
| `feat(mobile): adiciona login do responsável` | `feat(mobile): adicionar login do responsável` |
| `fix(backend): corrige validação de CPF` | `fix(backend): corrigir validação de CPF` |
| `test(mobile): cobre contrato de login` | `test(mobile): cobrir contrato de login` |
| `docs: registra convenção de commits` | `docs: registrar convenção de commits` |

### Tipos permitidos

| Tipo | Uso |
| :--- | :--- |
| `feat` | nova funcionalidade |
| `fix` | correção de bug |
| `chore` | tarefas de manutenção |
| `docs` | documentação |
| `style` | formatação (sem mudança de comportamento) |
| `refactor` | refatoração |
| `test` | testes |
| `perf` | performance |
| `ci` | integração contínua |
| `build` | build system |

### Exemplos completos

```text
feat(mobile): adiciona login do responsável

- Implementa a tela com Forui e o POST /api/v1/auth/responsavel/login.
- Persiste a sessão e abre o painel quando o token é válido.
```

```text
fix(backend): corrige conta de teste com nome e parentesco

- Ajusta o seed para Maria Silva (Mãe) e mantém a criação idempotente.
```
