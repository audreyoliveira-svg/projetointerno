# PRD — Cacttus Growth OS (MVP interno)

Versão 1.0 — 24/02/2026

## 1) Resumo do produto
Sistema interno para escalar a operação da Cacttus com foco em desenvolvimento humano + decisão orientada a dados, combinando:
- agenda/check-in diário por projeto (obrigatório)
- IDP anual
- feedback privado
- registros de 1:1
- quarterly review
- score de performance (numérico para liderança, qualitativo para colaborador)
- camada financeira por projeto para liderança/admin

## 2) Objetivos
### Negócio
- aumentar previsibilidade de capacidade e margem
- reduzir subjetividade em decisões de pessoas
- institucionalizar rituais de acompanhamento

### Cultura
- mais clareza de expectativas
- segurança psicológica com feedback estruturado
- autonomia com responsabilização via check-in

## 3) Público e permissões
- **member**: vê apenas seus dados; sem score numérico e sem financeiro
- **leader**: vê dados do time vinculado, score numérico e dashboards
- **admin**: acesso total

## 4) Escopo MVP
- login + perfis
- check-in diário obrigatório (seg–sex)
- projetos (cadastro + status)
- IDP anual + objetivos
- 1:1 (registro + histórico)
- feedback privado
- quarterly review
- score + dashboard de liderança
- camada financeira por projeto (liderança)

## 5) Regras do check-in (gate)
- em dia útil, sem lançamento válido do dia: bloqueia sistema e redireciona para tela única “Check-in do dia”
- exige ao menos 1 bloco na manhã e 1 bloco na tarde
- manhã: `07:00–12:59`; tarde: `13:00–20:00`
- sem sobreposição
- sem bloco único contínuo `>= 8h`
- sem bloco cruzando turnos (ex.: `09:00–17:00`)
- edição livre até `23:59` do próprio dia; após isso somente leader/admin
- alterações devem ser auditadas

## 6) Fórmula de score (MVP)
- Desenvolvimento: 30%
- Execução: 30%
- Cultura: 20%
- Estratégico: 20%

Saída para colaborador (sem número):
- Evolução sólida
- Evolução acelerada
- Precisa de apoio

## 7) Waves
### Wave 1 — fundação
- auth + roles + RLS
- projetos
- agenda com gate + validações + visão semanal

### Wave 2 — pessoas
- IDP
- 1:1
- feedback privado

### Wave 3 — performance e gestão
- quarterly review
- score + dashboard liderança
- camada financeira consolidada por projeto
