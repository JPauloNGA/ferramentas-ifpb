# Templates

Esta pasta reúne **templates prontos** para você usar no **README de perfil do GitHub**, que é pouco conhecido por quem está começando.

---

## Índice

- [O que é um README de perfil?](#-o-que-é-um-readme-de-perfil)
- [Como funciona (regra do GitHub)](#-como-funciona-regra-do-github)
- [Templates disponíveis](#-templates-disponíveis)
- [Como usar um template](#-como-usar-um-template)
- [Dicas](#-dicas)

---

## O que é um README de perfil?

O **README de perfil** é um arquivo `README.md` que aparece **no topo da sua página de perfil do GitHub** — aquela em `github.com/seu-usuario`.

É a primeira coisa que recrutadores, colegas e professores veem quando entram no seu perfil. Serve para você se apresentar, mostrar tecnologias que domina, projetos em destaque, formas de contato, etc.

---

## Como funciona (regra do GitHub)

Para o README aparecer no seu perfil, o GitHub exige **duas condições**:

1. **O repositório precisa ter o mesmo nome do seu usuário.**
   - Se seu usuário é `joaosilva`, o repositório tem que se chamar `joaosilva`.
   - Precisa ser **exatamente igual** — maiúsculas/minúsculas contam.

2. **O `README.md` precisa estar na raiz do repositório.**
   - Não pode estar em subpasta.

Quando as duas condições são atendidas, o GitHub exibe o README automaticamente no topo do perfil. Não precisa configurar nada além disso.

### Passo a passo para ativar

1. No GitHub, clique em **New repository**.
2. Em **Repository name**, digite **exatamente o seu nome de usuário** (ex.: `joaosilva`).
3. Marque **Public** (precisa ser público para aparecer no perfil).
4. Marque **Add a README file**.
5. Clique em **Create repository**.
6. Edite o `README.md` colando o conteúdo do template escolhido.
7. Acesse `github.com/seu-usuario` — o README vai aparecer no topo.

> Se você já tem um repositório com o nome do seu usuário (criado automaticamente pelo GitHub ao criar a conta), não precisa criar outro — só edite o `README.md` dele.

---

## Templates disponíveis

| Template | Descrição | Ideal para |
|----------|-----------|------------|
| [`Perfil_Minimalista.md`](./Perfil_Minimalista.md) | Texto simples e direto, sem imagens nem serviços externos, com apresentação curta, o que está fazendo agora e as tecnologias. | Quem está começando e quer algo rápido |
| [`Perfil_Estilo_Terminal.md`](./Perfil_Estilo_Terminal.md) | Visual de linha de comando, com whoami, ls e cat, e badges coloridos das tecnologias. | Quem curte o clima de programador, gosta de Linux e terminal, e quer um perfil com personalidade sem muito trabalho." |
| [`Perfil_Portfolio_Projetos.md`](./Perfil_Portfolio_Projetos.md) | Cabeçalho centralizado, links de contato e uma tabela de projetos com descrição e tecnologias. | Quem já tem repositórios para mostrar e quer que recrutadores ou professores vejam o trabalho logo de cara, como em candidatura a estágio. |
| [`Perfil_Estatisticas_Badges.md`](./Perfil_Estatisticas_Badges.md) | Cabeçalho com badges, contador de visitas e gráficos automáticos de atividade e linguagens mais usadas. | Quem já programa com frequência e quer um perfil visual que se atualiza sozinho. Depende de serviços externos e só fica bom depois que a pessoa tem alguns repositórios públicos. |
| [`Perfil_Card.md`](./Perfil_Card.md) | Cartão centralizado, com frase de efeito e seções que abrem e fecham ao clicar (projetos, tecnologias, contato). | Quem tem bastante coisa para contar, mas quer um perfil organizado e compacto, sem uma página enorme. |

---

## Como usar um template

1. **Escolha um template** na tabela acima e abra o arquivo.
2. **Copie todo o conteúdo** (Ctrl+A, Ctrl+C).
3. **Crie ou edite** o repositório com o nome do seu usuário (veja [Como funciona](#-como-funciona-regra-do-github)).
4. **Cole o conteúdo** no `README.md` desse repositório.
5. **Substitua os placeholders** — todos os textos entre `{{ }}` ou `SEU-...` são para você trocar:
   - `SEU-NOME` → seu nome
   - `SEU-USUARIO` → seu usuário do GitHub
   - `seu@email.com` → seu e-mail
   - etc.
6. **Faça o commit** e acesse `github.com/seu-usuario` para conferir.

---

## Dicas

- **Mantenha atualizado** — o README de perfil é seu cartão de visitas no GitHub.
- **Seja objetivo** — ninguém lê um README de perfil gigante. Prefira algo curto e claro.
- **Use badges com moderação** — badges ajudam, mas em excesso poluem.
- **Teste no modo escuro e claro** — algumas imagens e cores ficam ruins em um dos temas.
- **Não coloque dados pessoais sensíveis** (telefone, endereço, CPF).
- **Não copie o template sem trocar os placeholders** — é o erro mais comum.

---

## Links úteis

- [Documentação oficial do GitHub sobre README de perfil](https://docs.github.com/pt/account-and-profile/setting-up-and-managing-your-github-profile/customizing-your-profile/managing-your-profile-readme)
- [Shields.io](https://shields.io/) — gerador de badges
- [GitHub Readme Stats](https://github.com/anuraghazra/github-readme-stats) — estatísticas do GitHub em imagem
- [Simple Icons](https://simpleicons.org/) — ícones de tecnologias