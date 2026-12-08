# Galeria dos Saberes — IFCE Campus Boa Viagem

Aplicação full-stack para publicação e exposição de trabalhos acadêmicos. Front-end React/Vite hospedado no **Cloudflare Pages**, API nas **Pages Functions** (Cloudflare Workers), banco **Cloudflare D1** e fotografias no **Cloudflare R2**. Não utiliza Firebase nem Supabase.

## Como funciona o QR Code

1. O visitante clica em **Publicar um trabalho** e cria um espaço exclusivo.
2. O servidor gera um token aleatório e um endereço permanente `/enviar/TOKEN`.
3. O QR Code é criado no navegador com a biblioteca `qrcode` e aponta para esse endereço.
4. O estudante escaneia, preenche os dados e envia até 6 fotografias.
5. A publicação fica pendente e só aparece na galeria após aprovação no painel `/admin`.
6. A página publicada também oferece QR Code próprio, download, compartilhamento e impressão.

## Requisitos

- Node.js 20 ou superior e npm
- Conta Cloudflare com Pages, Workers/Pages Functions, D1 e R2 habilitados
- Conta GitHub (opcional, para deploy contínuo)

## 1. Instalação

```bash
npm install
npm run dev
```

Para testar API + Pages Functions localmente, use `npx wrangler pages dev dist` depois de gerar o build (ver seção 4).

## 2. Criar banco D1 e bucket R2

```bash
npx wrangler login
npx wrangler d1 create galeria-dos-saberes-db
npx wrangler r2 bucket create galeria-dos-saberes-fotos
```

Copie o `database_id` retornado e substitua `PREENCHA_COM_O_ID_DO_D1` em `wrangler.toml`. O nome do banco e do bucket deve corresponder ao arquivo de configuração.

Aplicar as tabelas no banco remoto:

```bash
npx wrangler d1 migrations apply galeria-dos-saberes-db --remote
```

Para banco local:

```bash
npx wrangler d1 migrations apply galeria-dos-saberes-db --local
```

## 3. Segredos e bindings no Cloudflare Pages

O arquivo `wrangler.toml` declara os bindings `DB` e `PHOTOS`. Ao conectar o projeto Pages ao Git, mantenha o arquivo na raiz para que o Wrangler reconheça as configurações.

No painel Cloudflare: **Workers & Pages → seu projeto Pages → Settings → Variables and Secrets**. Configure, nos ambientes Production e Preview conforme necessário:

- `ADMIN_PASSWORD`: senha forte para acessar `/admin`.
- `SESSION_SECRET`: segredo aleatório longo para assinar a sessão. Gere com `openssl rand -hex 32`.

Não coloque esses valores no GitHub, no código ou em variáveis `VITE_`.

## 4. Testar localmente

```bash
npm run build
npx wrangler pages dev dist
```

O Pages Dev carrega as Functions da pasta `functions/` e os bindings definidos no `wrangler.toml`. Para testar os segredos localmente, crie `.dev.vars` (não envie ao Git):

```env
ADMIN_PASSWORD="uma-senha-local-forte"
SESSION_SECRET="uma-chave-aleatoria-de-64-caracteres-ou-mais"
```

## 5. Publicar no Cloudflare Pages

### Pela interface (GitHub)

1. Envie todo o conteúdo desta pasta ao repositório `EliardoKaique/galeria-dos-saberes`.
2. No Cloudflare, abra **Workers & Pages → Create application → Pages → Connect to Git**.
3. Selecione o repositório `EliardoKaique/galeria-dos-saberes`.
4. Build command: `npm run build`.
5. Build output directory: `dist`.
6. Salve e aguarde o primeiro deploy.
7. Confirme os bindings D1/R2 e os segredos em Settings.

### Pela linha de comando

```bash
npm install
npm run build
npx wrangler pages deploy dist --project-name galeria-dos-saberes
```

Se o projeto Pages ainda não existir, crie-o no painel primeiro ou siga o assistente do Wrangler. Depois, associe um domínio personalizado em **Custom domains** (opcional).

## 6. Estrutura do projeto

- `src/`: interface React responsiva e QR Code.
- `functions/api/[[path]].js`: encaminha rotas `/api/*` ao Worker.
- `functions/media/[[path]].js`: entrega objetos do R2.
- `worker/index.js`: API, autenticação administrativa, upload e moderação.
- `migrations/0001_init.sql`: tabelas D1.
- `public/`: imagens institucionais fornecidas e redirecionamento SPA.
- `wrangler.toml`: bindings D1 e R2.

## 7. Painel administrativo

Acesse `https://SEU-SITE.pages.dev/admin`, informe `ADMIN_PASSWORD` e aprove, rejeite, edite ou exclua publicações. A sessão usa cookie HttpOnly, Secure e SameSite=Lax com validade de 8 horas. Use **Sair** para encerrar.

## 8. Limites e segurança

- Até 6 fotografias por envio, JPG/PNG/WEBP, 8 MB cada.
- Fotografias armazenadas no R2; metadados armazenados no D1.
- A galeria pública lista somente trabalhos aprovados.
- O token do QR Code é aleatório e de uso único para envio.
- Antes de divulgar publicamente, configure Cloudflare Rate Limiting para `POST /api/slots` e `POST /api/submit/*`. Recomenda-se adicionar Turnstile, política de privacidade e autorização de uso de imagem.
- A senha administrativa deve ser compartilhada apenas com responsáveis autorizados.

## 9. Identidade visual

As imagens institucionais fornecidas estão em `public/ifce-10-anos.webp` e `public/ifce-10-anos-simbolo.webp`. O design usa verde, vermelho, branco e preto. A composição artística tipográfica da capa é complementar e não redesenha a marca institucional.
