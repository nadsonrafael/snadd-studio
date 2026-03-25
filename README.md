# Snadd Studio — Deploy Completo

## 1. Configurar o Supabase

1. Acesse seu projeto em https://jvnamnzojiskjauysben.supabase.co
2. Vá em **SQL Editor**
3. Cole o conteúdo do arquivo `supabase-setup.sql` e clique em **Run**
4. Isso cria todas as tabelas e configurações de segurança

## 2. Subir para o GitHub

1. Acesse github.com e crie um repositório chamado `snadd-studio`
2. Faça upload de todos esses arquivos
3. O arquivo `.env.local` NÃO deve ir para o GitHub (contém segredos)

## 3. Deploy no Vercel

1. Acesse vercel.com
2. Importe o repositório `snadd-studio`
3. Antes de fazer deploy, adicione as variáveis de ambiente:
   - `ANTHROPIC_API_KEY` = sua chave sk-ant-...
   - `NEXT_PUBLIC_SUPABASE_URL` = https://jvnamnzojiskjauysben.supabase.co
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY` = eyJhbGci... (a chave longa)
   - `ADMIN_PASSWORD` = admin2025 (mude depois)
4. Clique em Deploy

## 4. Testar

- Acesse o link do Vercel
- Crie uma conta de teste
- Teste a geração de posts com IA
- Acesse o painel admin via /api/admin

## Estrutura do projeto

- `pages/index.js` — Plataforma completa em React
- `pages/api/generate.js` — IA (chave Anthropic no servidor)
- `pages/api/auth.js` — Login e cadastro
- `pages/api/admin.js` — Painel administrativo
- `lib/supabase.js` — Conexão com banco de dados
- `supabase-setup.sql` — Criar tabelas no Supabase
