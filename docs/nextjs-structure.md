# Estrutura sugerida — Next.js + Tailwind + shadcn/ui

## Stack
- Frontend: Next.js App Router + Tailwind + shadcn/ui
- Backend: Supabase (Auth, Postgres, RLS, Storage)
- Hosting: Vercel + Supabase

## Estrutura de pastas
```txt
src/
  app/
    (auth)/login/page.tsx
    (gate)/check-in/page.tsx
    (protected)/layout.tsx
    (protected)/home/page.tsx
    (protected)/agenda/page.tsx
    (protected)/projetos/page.tsx
    (protected)/idp/page.tsx
    (protected)/feedbacks/page.tsx
    (protected)/one-on-ones/page.tsx
    (protected)/quarterly-review/page.tsx
    (protected)/leader/dashboard/page.tsx
    api/
      checkin/route.ts
      score/route.ts
  components/
    checkin/
      checkin-form.tsx
      shift-block.tsx
      gate-banner.tsx
    agenda/
      weekly-board.tsx
      entry-editor.tsx
    idp/
      goal-card.tsx
      progress-meter.tsx
    feedback/
      inbox.tsx
      feedback-compose.tsx
    leader/
      score-table.tsx
      allocation-chart.tsx
      margin-card.tsx
  services/
    supabase/client.ts
    auth.ts
    gate.ts
    time-entry.ts
    score.ts
    permissions.ts
  lib/
    validations/
      time-entry.ts
      checkin-gate.ts
```

## Regras de navegação (gate)
1. Usuário autentica.
2. Em dias úteis, middleware/service verifica check-in válido no dia.
3. Se inválido: redireciona para `/check-in`.
4. Após completar manhã + tarde e passar validações, libera rotas protegidas.

## Contratos mínimos
- `services/gate.ts`
  - `hasValidCheckinToday(userId): Promise<boolean>`
- `services/time-entry.ts`
  - `createEntry(payload)`
  - `updateEntry(entryId, payload)`
  - `listWeekEntries(userId, weekStart)`
- `services/score.ts`
  - `getQualitativeStatus(userId, year, quarter)` (member)
  - `getTeamNumericScores(leaderId, year, quarter)` (leader/admin)
