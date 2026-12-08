# Galeria dos Saberes — IFCE Campus Boa Viagem

Aplicação React + Vite + Supabase para divulgar trabalhos acadêmicos com páginas públicas e QR Codes permanentes.

## O que está implementado

- Galeria pública com busca por título, estudante, curso e descrição.
- Formulário responsivo de publicação com validação e upload de até 5 imagens (5 MB por imagem).
- Persistência de dados no Supabase.
- Página individual em `/publicacao/<UUID>`.
- QR Code real para a URL permanente, com opção de baixar/compartilhar.
- RLS no banco: visitantes podem ler publicações e inserir novas; não há políticas públicas de edição ou exclusão.
- Layout adaptado para celular.

## 1. Criar e configurar o Supabase

1. Crie um projeto em https://supabase.com/.
2. Abra **SQL Editor**, cole e execute todo o conteúdo de `supabase/schema.sql`.
3. Em **Project Settings → API**, copie a Project URL e a chave `anon`/publishable.
4. Copie `.env.example` para `.env` e preencha:

```env
VITE_SUPABASE_URL=https://SEU-PROJETO.supabase.co
VITE_SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA_ANON
VITE_SITE_URL=https://seu-dominio.com
```

A chave pública anon pode ficar no frontend quando as políticas RLS estiverem corretas. **Nunca coloque a chave `service_role` no navegador ou no repositório.**

## 2. Rodar localmente

Requer Node.js 20 ou superior.

```bash
npm install
npm run dev
```

Abra a URL mostrada pelo Vite.

## 3. Publicar na internet

Faça upload deste projeto para um repositório Git e importe-o no Vercel ou Netlify.

- Build command: `npm run build`
- Output directory: `dist`
- Configure as três variáveis de ambiente do `.env` no painel da hospedagem.
- Configure o fallback de SPA para que rotas como `/publicacao/UUID` entreguem `index.html`.

Para Vercel, crie `vercel.json` com:

```json
{
  "rewrites": [{"source": "/(.*)", "destination": "/index.html"}]
}
```

Para Netlify, crie `public/_redirects` contendo:

```text
/* /index.html 200
```

Depois de publicar, atualize `VITE_SITE_URL` com o domínio definitivo e faça novo deploy. Assim os QR Codes apontam para o endereço público correto.

## 4. Identidade visual e logotipo comemorativo

O projeto usa uma paleta institucional inspirada em azul, verde-água e amarelo, com assinatura tipográfica provisória “IFCE • Campus Boa Viagem — 10 anos”. Substitua o símbolo provisório em `src/App.jsx` pela logo oficial comemorativa e ajuste as variáveis de cor no início de `src/styles.css` após inserir os arquivos oficiais. A imagem de referência mencionada não veio anexada nesta conversa.

## Segurança e moderação

O banco impede UPDATE e DELETE por visitantes via ausência de políticas dessas operações. Como o formulário é público, qualquer pessoa com acesso ao site pode tentar enviar conteúdo. Antes de uma divulgação institucional ampla, recomenda-se acrescentar moderação por equipe do campus (status pendente/aprovado), CAPTCHA/Turnstile, limites de envio e uma rotina de denúncia. Não publique dados pessoais desnecessários. A política atual aceita novas publicações diretamente como publicadas para cumprir o fluxo público simples.
