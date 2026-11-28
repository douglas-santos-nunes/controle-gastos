# Controle de Gastos

Painel pessoal de controle de gastos, em uma página só (`index.html`).

- Os dados ficam no Supabase, numa linha por usuário, protegidos por login e RLS (ver `supabase.sql`).
- A chave usada na página é a *publishable key*, feita para ficar no navegador; sem login, as tabelas não podem ser lidas.
- Nenhum dado pessoal fica neste repositório. Backups (`*.json`) estão no `.gitignore`.
