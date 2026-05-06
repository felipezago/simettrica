# Implementation Plan: Guest Account Promotion (Simettrica)

**Branch**: `001-anonymous-promotion` | **Date**: 2026-05-06 | **Spec**: `specs/001-anonymous-promotion/spec.md`
**Input**: Feature specification from `specs/001-anonymous-promotion/spec.md`

**Note**: Generated via Speckit plan workflow (`.specify/templates/plan-template.md`).

## Summary

Evitar a criação de múltiplos usuários anônimos ao longo do funil (logout → login → cadastro) promovendo o usuário anônimo no momento do cadastro (sem trocar UID) e impedindo auto-login anônimo imediato após logout explícito.

Resultados esperados:
- Cadastro a partir de guest vira “upgrade” do mesmo usuário (preserva progresso).
- Logout explícito deixa o app na tela de login (não cria novo anônimo automaticamente).
- Instrumentação de eventos para medir taxa de promoção e conflitos.

## Technical Context

**Language/Version**: Dart 3.x (Flutter; ver `pubspec.yaml`)  
**Primary Dependencies**: Flutter + Provider; Firebase (Auth/Firestore/Remote Config/Analytics); Branch SDK; RevenueCat; Google Mobile Ads  
**Storage**: Firestore + SharedPreferences  
**Testing**: `flutter test` + `flutter analyze` + `dart format`  
**Target Platform**: iOS + Android
**Project Type**: mobile-app (Flutter)  
**Performance Goals**: manter ~60 fps nos fluxos principais; não bloquear o primeiro frame  
**Constraints**: falha segura para integrações; evitar trabalho pesado no thread de UI; manter UX consistente  
**Scale/Scope**: base existente; mudanças compatíveis; sem novas telas grandes

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Derivado de `.specify/memory/constitution.md`:
- Qualidade: manter `flutter analyze` limpo; `dart format`; adicionar/ajustar testes para a lógica nova quando viável.
- UX: sem estilos fora do tema; estados de loading/erro consistentes; textos via `l10n` quando houver mudanças.
- Performance: não bloquear UI na inicialização/cadastro; usar “best-effort” para telemetria.
- Confiabilidade: não impactar fluxo de medição.
- Telemetria: sem logar dados sensíveis (não registrar email/senha).

GATE status: **PASS (planejado)**.

## Project Structure

### Documentation (this feature)

```text
specs/001-anonymous-promotion/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
└── tasks.md
```

### Source Code (repository root)

```text
lib/
├── main.dart                         # AuthGate (guest auto-signin)
├── data/services/user_service.dart   # register/login/logout
├── features/user/providers/          # user state
└── features/user/pages/              # login/signup/settings

test/
└── ...                               # adicionar testes unitários onde for possível
```

**Structure Decision**: Manter a estrutura atual por camadas (`core/`, `data/`, `features/`) e implementar a lógica de promoção no `UserService`, com pequenas adaptações em `AuthGate` e nas páginas de login/cadastro.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | N/A | N/A |

## Detailed Plan (no code)

### Phase 0 — Research & Decisions

1. Definir a estratégia de promoção do guest (Auth): usar “link” de credencial para manter o mesmo UID.
2. Definir a estratégia para evitar novos anônimos após logout explícito: chave local em SharedPreferences para suprimir auto guest sign-in.
3. Definir como tratar conflitos (email já usado): erro claro + caminho para login sem descartar a sessão guest automaticamente.

**Output**: `research.md` com decisões e alternativas.

### Phase 1 — Design & Contracts

#### A) Promoção de usuário anônimo no cadastro (P1)

**Goal**: ao cadastrar com email/senha a partir de guest, promover o mesmo usuário sem criar um novo usuário no Auth.

Steps:
1. Alterar `UserService.registerUser(...)` para:
  - Se `currentUser?.isAnonymous == true`: executar promoção via “link” de credencial (email/senha) no usuário atual.
  - Caso contrário: manter o fluxo atual de criação (`createUserWithEmailAndPassword`).
2. Após a promoção bem-sucedida:
  - Atualizar `users/{uid}` (Firestore) garantindo `isAnonymous=false` e preenchendo `name/email/preferredLang/indicationCode`.
  - Garantir que a UI reflita a mudança sem precisar reiniciar o app.
3. Em caso de falha:
  - Não fazer `signOut` e não criar/alternar para um novo usuário.
  - Retornar erro tratável pela UI.

Acceptance criteria:
- Cadastro iniciado como guest termina com o mesmo `uid` (não cria um segundo usuário).
- Progresso e dados vinculados ao UID permanecem acessíveis após o cadastro.

#### B) Conflitos (P3): email já existe

**Goal**: erro claro e caminho de resolução sem “perder” a sessão guest automaticamente.

Steps:
1. Detectar o erro de conflito (ex.: “email already in use”) na tentativa de link.
2. Expor um retorno específico para a UI (“conflict”) para:
  - Mostrar mensagem (via `l10n`) e oferecer navegação para login.
  - Manter a sessão guest até o usuário explicitamente escolher fazer login.

Acceptance criteria:
- Conflito não gera novo guest.
- Usuário consegue sair do fluxo de cadastro e ir para login com feedback claro.

#### C) Evitar auto criação de guest após logout explícito (P2)

**Goal**: ao tocar em “sair”, o app deve ir para login (sem criar um novo usuário anônimo automaticamente como efeito colateral).

Steps:
1. Introduzir uma flag persistida em SharedPreferences (ex.: `guest_auto_signin_suppressed=true`) quando o usuário executar logout explícito.
2. Ajustar o `AuthGate` (em `main.dart`) para:
  - Só executar `_ensureGuestSignin()` se `guestAuthEnabled==true` e `guest_auto_signin_suppressed != true`.
  - Caso esteja suprimido, renderizar `LoginPage` diretamente.
3. Limpar a flag quando o usuário:
  - fizer login com conta existente com sucesso;
  - concluir cadastro/promoção com sucesso;
  - escolher “continuar como convidado”.

Acceptance criteria:
- Logout explícito não cria automaticamente um novo usuário anônimo.
- Usuário ainda pode entrar como guest manualmente.

#### D) Telemetria (FR-007)

**Goal**: medir conversão e problemas sem logar dados sensíveis.

Steps:
1. Instrumentar eventos (Analytics) para:
  - início/finalização/falha da promoção;
  - conflitos de credencial;
  - casos em que auto guest sign-in foi suprimido.
2. Não registrar email/senha nos parâmetros.

### Phase 1 Outputs

- `data-model.md`: entidades e estado local relevantes.
- `contracts/`: “contratos” internos (nomes de eventos/chaves persistidas) se necessário; caso contrário, apenas `README` documentando “none”.
- `quickstart.md`: roteiro de teste manual + comandos.

### Phase 1 — Agent Context Update

Atualizar `.github/copilot-instructions.md` para apontar para este plano.

## Re-check Constitution (post-design)

- Confirmar que não há bloqueio de UI nos fluxos.
- Confirmar que as mudanças são localizadas (Auth + UI do cadastro/login).
