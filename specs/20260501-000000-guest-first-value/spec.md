# Feature Spec: Guest-first + Indicação + Anti-abuso por instalação (Simettrica)

## Contexto
Hoje o app exige login e verificação de e-mail antes de acessar o principal valor (análise de simetria).
- Roteamento atual em `lib/main.dart`: usuário não autenticado → Login; autenticado e não verificado → EmailVerification; verificado → app.
- Tutorial (onboarding) já existe e deve ser mantido.
- Limite de uso diário hoje depende de `uid` e é persistido em `usageLimits/{uid}`.
- Indicação (embaixadoras) é capturada via Branch **na tela de Login** e gravada em SharedPreferences; no signup o `indicationCode` é gravado no perfil.
- Ofertas com desconto no paywall dependem de `indicationCode` e de `referredUsers` (hoje = contagem de usuários criados com esse código).
- Para free, screenshots são bloqueados via `no_screenshot`.

## Objetivo do produto
Reduzir fricção até o “primeiro valor” (primeira análise de simetria), aumentando retenção e conversão.

## Decisões obrigatórias (já tomadas)
1. **Guest experience robusta via Firebase Anonymous Auth**: na primeira abertura, autenticar automaticamente com Anonymous Auth (ou equivalente), garantindo `uid` estável.
2. **Anônimo não deve ser bloqueado por verificação de e-mail**.
3. **Indicação deve funcionar sem signup**: listener do Branch deve rodar no boot/global, persistir `indicationCode`, e associar ao usuário anônimo assim que possível.
4. **ReferredUsers passa a ser “instalações” atribuídas** e precisa de nova fonte de verdade (coleção `installations`/`referrals`) com prevenção básica de fraude.
5. **Limite de uso por device/instalação com rampa**: mais usos iniciais e ir diminuindo até chegar no `maxUsageLimit` do Remote Config; baseado em “dias desde instalação”.
6. **Watermark no lugar de bloquear screenshot**: permitir screenshot e aplicar watermark no resultado para free/baixa qualidade; premium remove watermark e tem alta qualidade.
7. **Ads**: interstitial não deve aparecer cedo demais (mínimo após 3 usos) e deve haver validação de impactos em retenção.

## Não-objetivos / restrições
- NÃO implementar código agora.
- NÃO criar novas telas complexas. Manter UX simples e fiel ao que já existe.
- Manter tutorial atual.
- Evitar quebra de dados atuais; considerar migração/compatibilidade (>= 500 usuários existentes).

## Requisitos funcionais

### R1) Autenticação: entrar direto como guest
- Ao abrir o app pela primeira vez (ou quando não houver usuário autenticado), o app MUST autenticar automaticamente com Firebase Anonymous Auth.
- O fluxo de roteamento MUST permitir que usuários anônimos acessem o app principal (Root) sem verificação de e-mail.
- Usuários autenticados com e-mail/senha continuam suportados.
- Deve existir caminho futuro para “upgrade/link de conta” sem perder dados do guest (não precisa criar nova UX complexa agora; o plano deve prever a abordagem técnica).

### R2) Identidade de instalação (anti-abuso + referrals)
- O app MUST ter um identificador estável de instalação (`installId`) persistido localmente.
- O app MUST persistir uma `installDate` localmente na primeira execução bem-sucedida.
- A lógica “dias desde instalação” MUST usar `installDate` (não data de criação de conta).

### R3) Limite de uso diário por instalação (deviceId/installId) + rampa
- O controle de uso diário MUST ser baseado em instalação/device (anti-abuso), não apenas `uid`.
- Deve existir uma “rampa” configurável que define um limite diário efetivo maior nos primeiros dias e que converge para `maxUsageLimit`.
- A rampa SHOULD ser configurável via Remote Config.
- Para usuários já existentes (logados), o sistema MUST preservar compatibilidade e migrar gradualmente para o novo modelo.

### R4) Indicação (Branch) no boot e atribuição sem signup
- Listener do Branch MUST iniciar no boot do app (inicialização/global), não em telas de autenticação.
- Quando houver `indicationCode` em deep link, o app MUST:
  - Persistir localmente (ex.: SharedPreferences) como “pending/attributed indicationCode”; e
  - Associar esse código à instalação atual e ao usuário (anônimo ou logado) assim que possível.
- O `indicationCode` MUST continuar disponível para:
  - Selecionar offering com desconto no paywall (mesmo para usuário anônimo).
- O código NÃO deve ser limpo cedo demais (apenas quando houver confirmação de que foi atribuído e persistido no backend conforme o contrato).

### R5) ReferredUsers = instalações atribuídas (com prevenção básica de fraude)
- Definir uma coleção de “instalações atribuídas” (ex.: `installations` e/ou `referrals`) contendo:
  - `installId` (id estável), `createdAt`, `installDate`, `platform`, `appVersion` (opcional),
  - `indicationCode` (quando houver),
  - marcador de atribuição (ex.: `attributedAt`, `attributionSource=branch`).
- Prevenção básica de fraude MUST:
  - Não contar múltiplas vezes a mesma instalação para um mesmo `indicationCode`.
  - Definir regra de “primeiro código vence” (ou “último código vence”) e documentar.
- O contador MUST suportar a regra de offering:
  - `>= 50` instalações atribuídas → `20_off`
  - `< 50` → `10_off`

### R6) Watermark em vez de bloquear screenshot
- Para usuários free (ou quando qualidade baixa), o resultado exportado/salvo MUST conter watermark.
- Para premium (e/ou quando qualidade alta), o resultado MUST ser sem watermark.
- O app MUST remover a dependência do bloqueio de screenshot como mecanismo de proteção para free.

### R7) Ads (interstitial policy)
- Interstitial MUST respeitar o mínimo de usos antes de aparecer (default = 3 via Remote Config).
- O plano MUST prever instrumentação e avaliação do impacto ads vs retenção.

## Critérios de aceite (alto nível)
1. Um usuário que instala o app e abre pela primeira vez consegue iniciar uma análise de simetria sem criar conta.
2. Usuário anônimo não cai em tela de verificação de e-mail.
3. Limite de uso diário funciona para guest e logado, baseado em instalação, com rampa por dias desde instalação.
4. Deep link Branch com `indicationCode` é capturado no boot e aplicado ao paywall para guest.
5. Contagem `referredUsers` passa a contar instalações atribuídas e não duplica a mesma instalação.
6. Resultado exportado para free contém watermark; premium remove.
7. Interstitial não aparece antes do mínimo configurado e os eventos necessários de analytics existem.

## Telemetria (eventos mínimos esperados)
Ver contrato em `contracts/analytics-events.md` (a ser criado no plano).

## Rollout e compatibilidade
- Entregar em fases com Remote Config para habilitar o novo fluxo gradualmente.
- Garantir que usuários existentes (email/senha) continuam conseguindo acessar o app e que seus dados em Firestore não são perdidos.
