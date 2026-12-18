# Ferramentas IFPB

**Coleção de ferramentas práticas para estudantes do IFPB — scripts, planilhas e utilitários que economizam tempo no dia a dia acadêmico.**

[![IFPB](https://img.shields.io/badge/IFPB-Ferramentas-2E7D32?style=for-the-badge)](https://www.ifpb.edu.br/)
[![GitHub](https://img.shields.io/badge/GitHub-ferramentas--ifpb-181717?style=for-the-badge&logo=github)](https://github.com/JPauloNGA/ferramentas-ifpb)
[![Licença](https://img.shields.io/badge/Licença-MIT-blue?style=for-the-badge)](./LICENSE)
[![Contribuições](https://img.shields.io/badge/Contribuições-Bem--vindas-orange?style=for-the-badge)](./CONTRIBUTING.md)

---

## Índice

- [Sobre o projeto](#sobre-o-projeto)
- [Conteúdo do repositório](#conteúdo-do-repositório)
  - [Scripts `.bat`](#scripts-bat)
  - [Planilhas](#planilhas)
  - [Utilitários](#utilitários)
  - [Templates](#templates)
- [Como usar](#como-usar)
- [Como contribuir](#como-contribuir)
- [Avisos importantes](#avisos-importantes)
- [Licença](#licença)
- [Autor](#autor)

---

## Sobre o projeto

Este repositório reúne ferramentas criadas para **facilitar a vida de estudantes do IFPB**, especialmente nos primeiros semestres, quando ainda estamos montando o ambiente de estudos.

A ideia é simples: **se resolve um problema recorrente, vira ferramenta aqui.**

- **Observação:** por mais que essas ferramentas existam, é sempre bom pesquisar sobre e entender o que cada coisa faz. Isso é um facilitador, mas não exclui conhecimento próprio sobre a área.

### O que você encontra aqui

- **Scripts `.bat`:** automatizam instalações e configurações no Windows.
- **Planilhas:** auxiliam em cálculos acadêmicos, como médias, CR e frequência.
- **Utilitários diversos:** ferramentas que surgirem para facilitar o cotidiano acadêmico.

---

## Conteúdo do repositório

### Scripts `.bat`

| Script | Descrição | Como usar |
|---|---|---|
| [`Configurar_Git_Python_Vscode_Ambiente_ADS.bat`](./scripts-bat/Configurar_Git_Python_Vscode_Ambiente_ADS.bat) | Configura o GIT, Python, VSCode e configura o ambiente dos demais.  | Duplo clique |

> **Dica:** execute os scripts como administrador caso alguma instalação falhe por falta de permissão.
>
> **Atenção:** alguns scripts podem exibir avisos do Windows SmartScreen. Antes de permitir a execução, verifique o código-fonte do arquivo.

---

### Planilhas

Planilhas prontas para auxiliar em cálculos acadêmicos comuns no IFPB.

| Planilha | Descrição | Download |
|---|---|---|
| [`Calculadora_de_Final_IFPB.xlsx`](./planilhas/Calculadora_de_Final_IFPB.xlsx) | Calcula a nota necessária para passar por final | [Baixar planilha](./planilhas/Calculadora_de_Final_IFPB.xlsx) |
| [`simulador-faltas.xlsx`](./planilhas/simulador-faltas.xlsx) | Mostra quantas faltas ainda são permitidas antes de atingir o limite de reprovação por frequência. (Em breve) | [Baixar planilha](./planilhas/simulador-faltas.xlsx) |

> **Formato:** todas as planilhas utilizam o formato `.xlsx`, compatível com Microsoft Excel, LibreOffice Calc e Google Planilhas.
>
> **Google Planilhas:** faça o upload do arquivo e abra-o com o Google Planilhas.

---

### Utilitários

Espaço destinado a ferramentas diversas que não se encaixam nas categorias anteriores.

| Ferramenta | Descrição | Link |
|---|---|---|
| Em breve | Novas ferramentas serão adicionadas futuramente. | — |

### 📄 Templates

Modelos prontos para você usar em projetos pessoais — incluindo **READMEs de perfil do GitHub**.

| Template | Descrição |
|----------|-----------|
| [`Perfil_Minimalista.md`](./templates/Perfil_Minimalista.md) | Texto simples e direto, sem imagens nem serviços externos, com apresentação curta, o que está fazendo agora e as tecnologias. |
| [`Perfil_Estilo_Terminal.md`](./templates/Perfil_Estilo_Terminal.md) | Visual de linha de comando, com whoami, ls e cat, e badges coloridos das tecnologias. |
| [`Perfil_Portfolio_Projetos.md`](./templates/Perfil_Portfolio_Projetos.md) | Cabeçalho centralizado, links de contato e uma tabela de projetos com descrição e tecnologias. |
| [`Perfil_Estatisticas_Badges.md`](./templates/Perfil_Estatisticas_Badges.md) | Cabeçalho com badges, contador de visitas e gráficos automáticos de atividade e linguagens mais usadas. |
| [`Perfil_Card.md`](./templates/Perfil_Card.md) | Cartão centralizado, com frase de efeito e seções que abrem e fecham ao clicar (projetos, tecnologias, contato). |

> Veja o [guia completo](./templates/README.md) na pasta `templates/` para entender o que é um README de perfil e como ativá-lo no seu GitHub.

---

## Como usar

### 1. Clonar o repositório

```powershell
git clone https://github.com/JPauloNGA/ferramentas-ifpb.git
cd ferramentas-ifpb
```

### 2. Navegar até a ferramenta desejada

Exemplo de acesso à pasta de scripts:

```powershell
cd scripts-bat
dir
```

### 3. Executar

- **Scripts `.bat`:** execute com duplo clique ou pelo PowerShell/CMD utilizando `.\nome-do-script.bat`.
- **Planilhas `.xlsx`:** abra utilizando Excel, LibreOffice Calc ou Google Planilhas.

---

## Como contribuir

Contribuições são **muito bem-vindas!** Se você desenvolveu uma ferramenta que pode ajudar outros estudantes, siga os passos abaixo para colaborar com o projeto.

### Fluxo de contribuição

**1. Faça um fork do repositório** pelo botão **Fork** no GitHub.

**2. Clone o seu fork** (substitua `SEU-USUARIO` pelo seu usuário do GitHub):

```powershell
git clone https://github.com/SEU-USUARIO/ferramentas-ifpb.git
cd ferramentas-ifpb
```

**3. Adicione o repositório original como `upstream`** para conseguir sincronizar seu fork futuramente:

```powershell
git remote add upstream https://github.com/DONO-ORIGINAL/ferramentas-ifpb.git
```

**4. Crie uma branch para sua contribuição:**

```powershell
git checkout -b feat/minha-ferramenta
```

**5. Adicione sua ferramenta na pasta correspondente:**

- `scripts-bat/` — scripts `.bat`
- `planilhas/` — planilhas `.xlsx`
- `utilitarios/` — ferramentas diversas

**6. Atualize o `README.md`**, adicionando sua ferramenta à tabela correspondente.

**7. Faça o commit e envie suas alterações para o seu fork:**

```powershell
git add .
git commit -m "feat: adiciona ferramenta X"
git push origin feat/minha-ferramenta
```

**8. Caso o repositório original tenha recebido atualizações, sincronize seu fork antes de abrir o Pull Request:**

```powershell
git fetch upstream
git checkout main
git merge upstream/main
git push origin main
git checkout feat/minha-ferramenta
git rebase main
```

**9. Abra um Pull Request no GitHub**, comparando:

- **Base:** `main` do repositório original.
- **Compare:** `feat/minha-ferramenta` do seu fork.

### Diretrizes

- Mantenha o padrão de nomes das ferramentas.
- Adicione uma linha na tabela do `README.md` descrevendo sua ferramenta.
- Teste scripts e planilhas antes de enviá-los.
- Utilize mensagens de commit descritivas (exemplo: `feat: adiciona script de instalação de X ferramenta`).
- Não envie arquivos grandes, senhas ou dados pessoais.

---

## Avisos importantes

- **Segurança:** execute scripts `.bat` apenas se confiar na fonte. Leia o código antes de executá-lo.
- **Compatibilidade:** os scripts `.bat` foram desenvolvidos para Windows. Usuários de Linux e macOS precisam adaptá-los para `.sh`.
- **Planilhas:** são ferramentas de apoio. Sempre confira os resultados com os regulamentos oficiais do IFPB.
- **Projeto independente:** esta iniciativa é desenvolvida por estudantes para estudantes e não possui vínculo oficial com o IFPB.

---

## Licença

Este projeto está licenciado sob a **MIT License**. Consulte o arquivo [LICENSE](./LICENSE) para obter mais informações.

Isso significa que você pode utilizar, modificar e compartilhar o projeto livremente, desde que mantenha os avisos de atribuição e licença.

---

## Autor

- **GitHub:** [@JPauloNGA](https://github.com/JPauloNGA)
- **Issues e sugestões:** [Abrir uma issue](https://github.com/JPauloNGA/ferramentas-ifpb/issues)

---

**Se este repositório foi útil para você, considere deixar uma estrela!**