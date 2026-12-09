# Horto Recanto da Fran — estoque das unidades

Site público onde os clientes veem quais plantas cada unidade tem — **Inoã, Barroco e Carlos Marighella** —, com quantidade e preço.
Só o administrador altera o estoque, entrando pela **Área do administrador** no rodapé do site.

- Site: https://barrinhos1.github.io/estoque-plantas/
- Catálogo inicial: 166 plantas comuns em hortos (quantidades e preços de exemplo; ajuste para os reais).

## Como funciona

| Parte | Onde fica | Quem altera |
|---|---|---|
| Visual e lógica do site | Este repositório (`index.html`, `dados.js`) | Só o dono do repositório no GitHub |
| Estoque (quantidades, preços, plantas novas) | Banco Supabase | Só o e-mail cadastrado na tabela `admins` |

Repositório público no GitHub quer dizer que qualquer um pode **ver** o código; só o dono pode **alterar**.
No Supabase, visitantes sem login só conseguem ler o estoque. As regras estão em `supabase.sql`.

## Usar no dia a dia

1. Abra o site e clique em **Área do administrador**, no rodapé.
2. Entre com o seu e-mail e senha.
3. Escolha uma unidade no topo para ajustar quantidades com − e +, ou clique numa planta para corrigir a contagem, mudar o preço, o estoque mínimo ou transferir entre unidades.
4. Os clientes veem as mudanças na hora.

## Trocar o administrador (por exemplo, se o horto for vendido)

1. No Supabase, em **Authentication → Users → Add user**, crie o login do novo responsável (marque *Auto confirm user*).
2. No **SQL Editor**, rode, trocando os e-mails:

   ```sql
   update public.admins set email = 'novo@email.com' where email = 'antigo@email.com';
   ```

3. Se quiser, apague o usuário antigo em **Authentication → Users**.

Para passar também o site, transfira este repositório em **Settings → General → Transfer ownership** no GitHub, e o projeto Supabase convidando a pessoa para a organização.

## Instalar do zero em outro projeto Supabase

1. Crie um projeto em [supabase.com](https://supabase.com) (região São Paulo).
2. No **SQL Editor**, cole `supabase.sql`, troque `SEU-EMAIL@exemplo.com` pelo e-mail do administrador e clique em **Run**.
3. Em **Authentication → Sign In / Providers**, desligue *Allow new users to sign up*.
4. Em **Authentication → Users → Add user**, crie o login do administrador.
5. Em **Project Settings → API Keys**, copie a chave **Publishable** (`sb_publishable_...`) e cole em `config.js`, junto com a URL do projeto.

**Nunca** coloque no `config.js` uma chave secreta (`sb_secret_...` ou `service_role`).

## Arquivos

- `index.html`: o site (visual e lógica).
- `dados.js`: catálogo das plantas e estoque de exemplo do modo local.
- `config.js`: liga o site ao banco Supabase.
- `supabase.sql`: estrutura do banco, regras de acesso e estoque inicial.
