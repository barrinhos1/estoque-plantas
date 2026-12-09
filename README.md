# Estoque das lojas

Sistema de estoque de plantas para quatro lojas: **Vivendas, Barroco, Alcino e Inoã**.
Mostra quantas plantas cada loja tem, o que precisa de reposição e o que circulou entre as lojas.
O catálogo inicial tem 166 plantas comuns em hortos.

O sistema é um site estático (`index.html`) que roda no GitHub Pages e funciona de dois jeitos:

| Modo | Como ativa | Onde ficam os dados |
|---|---|---|
| **Local** | `config.js` vazio (padrão) | Só no navegador de quem está usando. Bom para testar. |
| **Compartilhado** | `config.js` preenchido com o Supabase | Num banco online, igual para as quatro lojas, com login e atualização ao vivo. |

> Quantidades iniciais e preços são de exemplo. Ajuste para os números reais de cada loja.

---

## 1. Colocar o site no ar (GitHub Pages)

1. Crie um repositório no GitHub (por exemplo, `estoque-plantas`). Na conta gratuita, o GitHub Pages exige repositório **público**. O código não tem nenhum segredo: o estoque fica no Supabase, protegido por login.
2. Envie os arquivos desta pasta para o repositório: `index.html`, `config.js`, `supabase.sql`, `README.md` e `.nojekyll`.
   Pelo site do GitHub, use **Add file → Upload files** e arraste os arquivos.
3. No repositório, vá em **Settings → Pages**. Em *Build and deployment*, escolha **Deploy from a branch**, a branch `main` e a pasta `/ (root)`, e salve.
4. Em um ou dois minutos o site fica em `https://SEU-USUARIO.github.io/estoque-plantas/`.

Nesse ponto o sistema já funciona em **modo local**.

## 2. Compartilhar o estoque entre as lojas (Supabase, gratuito)

1. Crie uma conta e um projeto em [supabase.com](https://supabase.com). Use a região de São Paulo, se for oferecida.
2. No projeto, abra o **SQL Editor**, cole todo o conteúdo de `supabase.sql` e clique em **Run**.
   Isso cria as tabelas, as regras de acesso, a atualização ao vivo e o estoque inicial das 166 plantas.
3. Em **Authentication**:
   - desative o cadastro público de usuários (a opção que permite novos cadastros), para só a equipe entrar;
   - em **Users → Add user**, crie um usuário com e-mail e senha para cada pessoa ou loja.
4. Em **Project Settings → API Keys**, copie a chave **Publishable** (começa com `sb_publishable_`). A **Project URL** aparece na página inicial do projeto.
5. Edite `config.js` no GitHub (ícone de lápis) e cole os dois valores:

   ```js
   window.ESTOQUE_CONFIG = {
     supabaseUrl: "https://xxxxxxxx.supabase.co",
     supabaseAnonKey: "sb_publishable_..."
   };
   ```

6. Salve (*Commit changes*). Ao abrir o site, vai aparecer a tela de login. Depois de entrar, cada alteração aparece ao vivo nas outras lojas.

A chave *publishable* foi feita para ficar no código do site. Quem protege os dados é o login, junto com as regras criadas pelo `supabase.sql`. **Nunca** coloque no `config.js` uma chave secreta (`sb_secret_...` ou `service_role`).

## O que dá para fazer

- Ver o total de cada loja nas estufas do topo (clique numa estufa para filtrar a loja).
- Buscar por nome popular ou científico, filtrar por categoria e por "só o que repor".
- Ajustar quantidades com − e + (escolha uma loja) ou pelo painel de cada planta.
- Transferir plantas entre lojas, definir o estoque mínimo e o preço.
- Cadastrar plantas novas e excluir as que você cadastrou.
- Desfazer a última alteração e copiar o estoque em CSV para colar numa planilha.

## Arquivos

- `index.html`: o sistema inteiro (visual, catálogo e lógica).
- `config.js`: liga o modo compartilhado.
- `supabase.sql`: estrutura do banco e estoque inicial.
