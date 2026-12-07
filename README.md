# App Financeiro v0.1.1
Fundação experimental, sem dados financeiros. Node.js 22 recomendado.

## Publicação
1. Envie o conteúdo desta pasta (não a pasta externa) ao repositório privado.
2. Na Vercel, importe o repositório, preset Next.js, diretório raiz padrão.
3. Configure NEXT_PUBLIC_SUPABASE_URL e NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY com os valores públicos do painel Connect do Supabase. Nunca use service_role ou secret key.
4. Faça deploy. Em Supabase Authentication > URL Configuration, configure Site URL e Redirect URLs com a URL HTTPS exata da publicação. Mantenha confirmação de e-mail habilitada.
5. Teste cadastro, confirmação, login, logout, recuperação de senha, acesso sem sessão e duas contas distintas. Não use dados financeiros reais.

## Desenvolvimento local
Copie .env.example para .env.local e preencha os valores públicos. Execute npm install, npm run build, npm run dev. Gere e versione package-lock.json após instalação bem-sucedida. Revise npm audit antes de publicar.

## Limites
Sem tabelas financeiras, RLS financeira, notificações, IA ou funcionamento offline. Manifesto e ícones preparados; instalação precisa ser validada em dispositivos. O serviço de e-mail padrão do Supabase pode restringir destinatários; SMTP próprio pode ser necessário. Dependências e compilação não verificadas no ambiente de geração por falta de acesso ao registro npm. Não é uma versão de produção.

## Correção 0.1.1
Validação da URL e chave pública, normalização de /rest/v1, mensagens persistentes de configuração e diagnóstico de autenticação. Execute npm test (8 testes unitários). A chave precisa ser válida e pertencer ao projeto; o código não pode corrigir credenciais externas.

## v0.2.0
Antes de publicar, execute supabase/001_finance.sql no SQL Editor do projeto existente. Não altere variáveis de ambiente. Contas e categorias podem ser criadas; movimentações podem ser criadas, editadas e excluídas. Saldo considera lançamentos até hoje, em reais, e saldo inicial. Lançamentos futuros ficam no histórico, mas não no saldo nem nos totais até a data. Teste com dados fictícios e duas contas de usuário antes de inserir dados reais. Não inclui transferências, cartões ou notificações.

## v0.19.0
Central de inteligência: projeção de 90 dias, margem estimada, reserva configurável localmente e simulador sem gravação. Índice heurístico, não avaliação de crédito. Não requer nova migração SQL. Testar navegação Mais > Inteligência, valores, privacidade, responsividade e regressão antes de homologar.
