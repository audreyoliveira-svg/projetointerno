# Backlog inicial (formato: Contexto / Resultado Esperado / Critérios de Aceite)

## Card 1 — Auth + Profiles + Roles
**Contexto**: Precisamos de base de autenticação e autorização por role.
**Resultado Esperado**: Usuário loga e recebe permissões de member/leader/admin.
**Critérios de Aceite**:
- login por e-mail funcionando
- `profiles` criado com `role`, `leader_id`, `hourly_cost`
- RLS ativo e testado para acesso próprio/time/admin

## Card 2 — Gate de check-in diário
**Contexto**: Agenda é ritual obrigatório em dia útil.
**Resultado Esperado**: Sem check-in válido do dia, acesso bloqueado para demais módulos.
**Critérios de Aceite**:
- redireciona para `/check-in` em dias úteis sem lançamento válido
- exige manhã + tarde para desbloquear
- usuário com check-in válido acessa rotas protegidas

## Card 3 — Validações hard rule de agenda
**Contexto**: Evitar preenchimento inconsistente.
**Resultado Esperado**: Banco rejeita dados inválidos.
**Critérios de Aceite**:
- sem sobreposição de horários
- sem bloco >= 8h
- manhã apenas em `07:00–12:59`
- tarde apenas em `13:00–20:00`

## Card 4 — Projetos + camada financeira
**Contexto**: Liderança precisa de visão de custo/margem.
**Resultado Esperado**: CRUD de projetos com visibilidade financeira restrita.
**Critérios de Aceite**:
- leader/admin criam e editam projeto
- member visualiza sem campos financeiros
- leader/admin visualizam receita/custo/margem

## Card 5 — IDP anual + objetivos
**Contexto**: Formalizar evolução e plano individual.
**Resultado Esperado**: Usuário cria IDP anual com objetivos e progresso.
**Critérios de Aceite**:
- 1 IDP por usuário/ano
- objetivo com status e progresso (0-100)
- visão de objetivos atrasados

## Card 6 — Feedback privado
**Contexto**: Segurança psicológica com privacidade.
**Resultado Esperado**: Feedback só para receptor (e admin).
**Critérios de Aceite**:
- envio por qualquer autenticado
- leitura por receptor/autor/admin
- feedback não editável após envio

## Card 7 — 1:1 e histórico
**Contexto**: Ritual de acompanhamento entre líder e liderado.
**Resultado Esperado**: Registros de 1:1 com consulta histórica.
**Critérios de Aceite**:
- leader cria registro para membro do seu time
- member consulta seu histórico
- admin consulta todos

## Card 8 — Quarterly review + score
**Contexto**: Consolidar trimestre para decisão.
**Resultado Esperado**: self review + leader review + score consolidado.
**Critérios de Aceite**:
- review por trimestre (Q1..Q4)
- member visualiza status qualitativo
- leader/admin visualizam score numérico + breakdown
