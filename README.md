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
- [Como usar](#como-usar)
- [Como contribuir](#como-contribuir)
- [Avisos importantes](#avisos-importantes)
- [Licença](#licença)
- [Autor](#autor)

---

## Sobre o projeto

Este repositório reúne ferramentas criadas para **facilitar a vida de estudantes do IFPB**, especialmente nos primeiros semestres, quando ainda estamos montando o ambiente de estudos.

A ideia é simples: **se resolve um problema recorrente, vira ferramenta aqui.**

### O que você encontra aqui

- **Scripts `.bat`:** automatizam instalações e configurações no Windows.
- **Planilhas:** auxiliam em cálculos acadêmicos, como médias, CR e frequência.
- **Utilitários diversos:** ferramentas que surgirem para facilitar o cotidiano acadêmico.

---

## Conteúdo do repositório

### Scripts `.bat`

Scripts para **Windows** que automatizam tarefas repetitivas, facilitando a configuração do ambiente de estudos em poucos cliques.

| Script | Descrição | Como usar |
|---|---|---|
| [`instalar-python.bat`](./scripts-bat/instalar-python.bat) | Instala o Python e configura o `PATH` automaticamente. | Duplo clique ou `.\instalar-python.bat` no CMD. |
| [`instalar-node.bat`](./scripts-bat/instalar-node.bat) | Instala Node.js e npm via winget. | Duplo clique. |
| [`instalar-vscode.bat`](./scripts-bat/instalar-vscode.bat) | Instala VS Code e extensões recomendadas. | Duplo clique. |

> **Dica:** execute os scripts como administrador caso alguma instalação falhe por falta de permissão.
>
> **Atenção:** alguns scripts podem exibir avisos do Windows SmartScreen. Antes de permitir a execução, verifique o código-fonte do arquivo.

---

### Planilhas

Planilhas prontas para auxiliar em cálculos acadêmicos comuns no IFPB.

| Planilha | Descrição | Download |
|---|---|---|
| [`calculadora-media-ifpb.xlsx`](./planilhas/calculadora-media-ifpb.xlsx) | Calcula médias ponderadas por pesos. | [Baixar planilha](./planilhas/calculadora-media-ifpb.xlsx) |
| [`calculadora-cr.xlsx`](./planilhas/calculadora-cr.xlsx) | Calcula o Coeficiente de Rendimento (CR) a partir das notas e cargas horárias. | [Baixar planilha](./planilhas/calculadora-cr.xlsx) |
| [`simulador-faltas.xlsx`](./planilhas/simulador-faltas.xlsx) | Mostra quantas faltas ainda são permitidas antes de atingir o limite de reprovação por frequência. | [Baixar planilha](./planilhas/simulador-faltas.xlsx) |

> **Formato:** todas as planilhas utilizam o formato `.xlsx`, compatível com Microsoft Excel, LibreOffice Calc e Google Planilhas.
>
> **Google Planilhas:** faça o upload do arquivo e abra-o com o Google Planilhas.

---

### Utilitários

Espaço destinado a ferramentas diversas que não se encaixam nas categorias anteriores.

| Ferramenta | Descrição | Link |
|---|---|---|
| Em breve | Novas ferramentas serão adicionadas futuramente. | — |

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

Contribuições são muito bem-vindas! Se você desenvolveu uma ferramenta que pode ajudar outros estudantes, siga os passos abaixo para colaborar com o projeto.

### Fluxo de contribuição

**1. Faça um fork** do repositório pelo botão Fork no GitHub.

**2. Clone o seu fork:**

```bash
git clone https://github.com/JPauloNGA/ferramentas-ifpb.git
cd ferramentas-ifpb
```

**3. Crie uma branch para sua contribuição:**

```bash
git checkout -b feat/minha-ferramenta
```

**4. Adicione sua ferramenta** na pasta correspondente:

- `scripts-bat/`
- `planilhas/`
- `utilitarios/`

**5. Atualize o README.md**, adicionando sua ferramenta à tabela correspondente.

**6. Faça o commit e envie suas alterações:**

```bash
git add .
git commit -m "feat: adiciona ferramenta X"
git push origin feat/minha-ferramenta
```

**7. Abra um Pull Request** no GitHub para propor a inclusão da sua contribuição.

### Diretrizes

- Mantenha o padrão de nomes em letras minúsculas e separados por hífen (exemplo: `instalar-python.bat`).
- Adicione uma linha na tabela do README descrevendo sua ferramenta.
- Teste scripts e planilhas antes de enviá-los.
- Utilize mensagens de commit descritivas (exemplo: `feat: adiciona script de instalação do Git`).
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

Desenvolvido por estudantes do IFPB.

- **GitHub:** [@JPauloNGA](https://github.com/JPauloNGA)
- **Issues e sugestões:** [Abrir uma issue](https://github.com/JPauloNGA/ferramentas-ifpb/issues)

---

**Se este repositório foi útil para você, considere deixar uma estrela!**