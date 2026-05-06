# Research: Guest-first + Indicação + Anti-abuso por instalação

Este documento resolve os pontos “NEEDS CLARIFICATION” do plano e consolida decisões técnicas.

## 1) Identidade estável de instalação (installId)
- Decision: Usar um **installId** persistido localmente.
  - Implementação atual (MVP): tenta usar `deviceId` (quando disponível) e faz fallback para UUID persistido.
  - Próximo passo recomendado: trocar a origem preferida para **Firebase App Installations ID** quando a dependência/SDK for validada no projeto.
- Rationale:
  - `deviceInfo.androidInfo.id` e `identifierForVendor` podem não ser estáveis em reinstalação ou podem variar.
  - O Firebase Installations ID é desenhado para identificar instalações do app e tende a ser mais apropriado para anti-abuso e métricas por instalação.
- Alternatives considered:
  - Usar deviceId nativo (Android/iOS): risco de instabilidade e diferenças por OEM/OS.
  - Gerar UUID local: pode resetar na reinstalação (ok em alguns casos), mas menos consistente com “instalação” real.

## 2) Regra de atribuição de indicação (fraude/duplicidade)
- Decision: “**primeiro código vence**” por instalação.
  - Se uma instalação já tiver `indicationCode` atribuído no backend, novos links não sobrescrevem.
- Rationale:
  - Reduz incentivos de troca/abuso.
  - Simplifica o modelo e a auditoria.
- Alternatives considered:
  - “último código vence”: abre espaço para hijack de atribuição.

## 3) Fonte de verdade para instalações atribuídas (referredUsers)
- Decision: Criar coleção `installations/{installId}` no Firestore como fonte de verdade.
  - Campos mínimos: `installId`, `installDate`, `createdAt`, `platform`, `appVersion`, `uid` (opcional), `indicationCode` (opcional), `attributedAt` (opcional), `attributionSource`.
  - Contagem para offering: manter um agregado em `referral_stats/{indicationCode}` com `installCount`.
- Rationale:
  - Evita contar “contas” e passa a contar “instalações”.
  - Agregado evita custo/latência de consultas de contagem repetidas (especialmente no paywall).
- Alternatives considered:
  - Consultar via `count()` agregada do Firestore a cada abertura de paywall: simples, porém pode aumentar custo/latência e depender de suporte/SDK.
  - Usar BigQuery/Analytics como fonte: não é “source of truth” em tempo real para paywall.

## 4) Atualização do contador (referral_stats)
- Decision: Atualizar `referral_stats/{code}.installCount` via **Cloud Function** (trigger onCreate/onUpdate) ou equivalente backend.
- Rationale:
  - Confiabilidade e prevenção de fraude básicas (ex.: idempotência, deduplicação por installId).
  - Evita que o cliente possa manipular contagem.
- Alternatives considered:
  - Atualização no client: mais simples, mas frágil e suscetível a abuso.

## 5) Anonymous auth + upgrade/link
- Decision: Sempre autenticar com `signInAnonymously()` quando não houver sessão; ao criar conta (email/senha), preferir **link** do usuário anônimo com credencial (em vez de criar um novo UID).
- Rationale:
  - Mantém UID estável e evita perda de dados associados ao guest.
  - Simplifica migração (uso/instalação/indicação permanecem ligados).
- Alternatives considered:
  - Criar conta nova e migrar dados no backend: mais complexo e propenso a edge cases.

## 6) Limite de uso diário: chave de persistência
- Decision: Persistir uso diário em coleção `usageLimitsByInstall/{installId}` (ou `installations/{installId}/usage/{yyyy-mm-dd}`), e não mais apenas em `usageLimits/{uid}`.
- Rationale:
  - Funciona para guest e logado.
  - Mitiga criação de múltiplas contas para burlar o limite.
- Alternatives considered:
  - Manter somente `usageLimits/{uid}` e forçar guest sempre: não resolve abuso multi-conta.

## 7) Rampa de usos por “dias desde instalação” via Remote Config
- Decision: Introduzir chaves de Remote Config para definir a rampa (ex.: JSON/string list) e calcular `effectiveMaxUsageLimit` com base em `daysSinceInstall`.
- Rationale:
  - Permite calibrar conversão vs retenção sem deploy.
- Alternatives considered:
  - Hardcode no app: difícil iterar.

## 8) Watermark: onde aplicar
- Decision: Aplicar watermark no **bytes final** exportado/salvo quando free/low-quality.
- Rationale:
  - Não exige novas telas; aproveita o fluxo atual de “preview → salvar”.
  - Não interfere no fluxo de medição (performance/UX).
- Alternatives considered:
  - Watermark em overlay na UI durante medição: risco de atrapalhar análise e gerar jank.
## 9) Migração e Compatibilidade para Usuários Existentes

### 9.1) Limite de uso: `usageLimits/{uid}` → `usageLimitsByInstall/{installId}`

**Comportamento implementado:**
- Para usuários existentes (não-anônimos) que ainda não têm registro em `usageLimitsByInstall/{installId}`:
  - Uma migração one-shot (best-effort) copia `usageCount` e `lastUsedDate` de `usageLimits/{uid}` para `usageLimitsByInstall/{installId}`.
  - Após cópia bem-sucedida, o app passa a usar exclusivamente o documento de instalação.
- Para usuários anônimos (novos via guest-first): nenhum dado antigo existe; começam do zero.
- `DailyUsageService` (que usava `usageLimits/{uid}`) **permanece no codebase** mas não é mais chamado pelo `UserProvider`. Pode ser removido em sprint futura após confirmação que não há mais referências.

**Fallbacks:**
- Se a migração falhar (ex.: sem conexão), o usuário começa com `usageCount = 0` no novo documento. O custo é baixo (usuário ganha usos extras no dia da migração).
- Se `installId` não puder ser obtido, o serviço retorna limites conservadores.

**Firestore:**
- Documentos `usageLimits/{uid}` permanecem intactos (não são deletados automaticamente).
- Podem ser removidos manualmente após D+30 de confiança no novo sistema.

### 9.2) Indicação: `users/{uid}.indicationCode` (legado) → `installations/{installId}.indicationCode`

**Comportamento implementado:**
- Usuários existentes que têm `indicationCode` no doc `users/{uid}` continuam funcionando no paywall (campo ainda lido via `userProvider.user?.indicationCode`).
- Novos usuários (guest ou após reinstalação) recebem atribuição via `ReferralAttributionService`, que escreve tanto em `installations/{installId}` como em `users/{uid}` (best-effort mirror).

**Contagem de referrals:**
- A contagem passou de varrer `users` (onde `indicationCode == code`) para varrer `installations` (novo campo). Usuários existentes que só têm `indicationCode` em `users` **não serão contados** na nova query.
- **Ação recomendada (pós D+14):** script de backfill para copiar `indicationCode` de `users/{uid}` para o documento `installations/{installId}` correspondente, se possível associar via `uid`.

### 9.3) Screenshot blocking removido

- Chamadas de `disableScreenshots()` e `enableScreenshots()` foram removidas do fluxo de análise.
- O plugin `no_screenshot` permanece no `pubspec.yaml` e em `image.dart` para evitar breaking changes. Pode ser removido em sprint futura se não houver outros usos.
- Usuários existentes não notarão diferença exceto que screenshots do sistema voltam a funcionar normalmente.
