@echo off
rem ======================================================================
rem  Configurar_Git_ADS.bat  (versao 4)
rem  Diagnostica, repara e testa o ambiente Git, Python e VS Code dos alunos de ADS - IFPB
rem  Campus Soledade - Classroom 50.
rem
rem  NAO apaga repositorios, commits, pastas, credenciais ou historico.
rem  NAO faz logout. NAO aceita nem envia laboratorios.
rem  NAO usa setx. O PATH do usuario so recebe uma pasta ACRESCENTADA no
rem  final, com backup, e somente se o executavel existir de verdade.
rem  Python e VS Code: so instala o que estiver faltando. O projeto de exemplo
rem  (pasta, ola.py, .vscode e .venv) so e criado se ainda nao existir.
rem
rem  Codigo de saida: 0 = sem FALHA (pode haver AVISO), 1 = ha FALHA
rem  Textos sem acentos de proposito (evita erro de codificacao no CMD).
rem  O auxiliar em PowerShell fica no FIM deste arquivo (entre marcadores).
rem ======================================================================
setlocal EnableExtensions DisableDelayedExpansion
title Configurar ambiente Git - ADS IFPB Soledade - Classroom 50

set "EXIT_CODE=1"
set "OKS=0"
set "FALHAS=0"
set "AVISOS=0"
set "PATH_MUDOU=0"
set "INSTALOU=0"
set "HAS_NET=0"
set "GIT_OK=0"
set "GH_OK=0"
set "AUTH_OK=0"
set "PS_OK=0"
set "WINGET_CHECKED=0"
set "WINGET_OK=0"
set "ELEVADO=0"
set "PY_OK=0"
set "PY_EXISTS=0"
set "PY_CMD="
set "PIP_OK=0"
set "CODE_OK=0"
set "CODE_EXISTS=0"
set "EP_RC=-1"
rem  Python que sera instalado (troque aqui se quiser outra versao; PY_DIRNAME e o nome da pasta dela)
set "PY_ID=Python.Python.3.13"
set "PY_DIRNAME=Python313"
rem  1 = cria o projeto de exemplo com .venv e ola.py ; 0 = nao cria
set "CRIAR_EXEMPLO=1"
set "WRC=-1"
set "EXT_ID=foundation50/gh-student"
set "ADS_SELF=%~f0"

if defined USERPROFILE goto inicio
echo FALHA: a variavel USERPROFILE nao foi encontrada. Nao e possivel continuar.
goto fim

:inicio
cd /d "%USERPROFILE%" >nul 2>&1
if not defined LOCALAPPDATA set "LOCALAPPDATA=%USERPROFILE%\AppData\Local"
set "BASE=%LOCALAPPDATA%\ConfigurarGitADS"
mkdir "%BASE%\logs" >nul 2>&1
mkdir "%BASE%\backups" >nul 2>&1
if exist "%BASE%\logs\" goto base_ok
set "BASE=%TEMP%\ConfigurarGitADS"
mkdir "%BASE%\logs" >nul 2>&1
mkdir "%BASE%\backups" >nul 2>&1
:base_ok

set "STAMP="
for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss" 2^>nul`) do set "STAMP=%%T"
if not defined STAMP set "STAMP=%RANDOM%%RANDOM%"
set "LOG=%BASE%\logs\log_%STAMP%.txt"
set "BKP=%BASE%\backups\gitconfig_%STAMP%.bak"
set "MARK=%TEMP%\ads_bkp_%STAMP%.mark"
set "TMPV=%TEMP%\ads_tmp_%STAMP%.txt"
set "OUTF=%TEMP%\ads_out_%STAMP%.txt"
set "TMPS=%TEMP%\ads_scopes_%STAMP%.txt"
set "LABDIR=%USERPROFILE%\Laboratorios"
set "PYDIR=%USERPROFILE%\Python\Primeiro_Projeto"
set "ADS_LOG=%LOG%"
set "ADS_OUT=%TEMP%\ads_res_%STAMP%.txt"
set "ADS_PS1=%TEMP%\ads_helper_%STAMP%.txt"
set "ADS_BKPDIR=%BASE%\backups"
set "ADS_STAMP=%STAMP%"

>"%LOG%" echo Configurar_Git_ADS v4 - log de execucao %STAMP%
>>"%LOG%" ver

call :say "============================================================"
call :say "  CONFIGURADOR DO AMBIENTE GIT - ADS IFPB (Classroom 50)"
call :say "============================================================"
call :say ""
call :say "Este programa DIAGNOSTICA, REPARA e TESTA o seu computador:"
call :say "  Git, GitHub CLI, PATH, extensao gh-student, login no GitHub,"
call :say "  configuracoes do Git, a pasta de laboratorios, Python, pip,"
call :say "  Visual Studio Code (com extensao Python) e um projeto de exemplo com .venv."
call :say "Pode ser executado quantas vezes quiser. NADA e apagado."
call :say "Nenhuma senha e digitada aqui: o login e feito no navegador."
call :sayvar "Registro desta execucao: " LOG

call :preflight
call :merge_path
call :locate_known
call :check_net

call :ensure_git
call :ensure_gh
call :ensure_path
call :ensure_auth
call :ensure_ext
call :ensure_gitcfg
call :ensure_labdir
call :ensure_python
call :ensure_vscode
call :ensure_pyenv
call :final_report
goto fim

rem ======================================================================
rem  ETAPAS
rem ======================================================================

:preflight
rem extrai o auxiliar PowerShell (que fica no fim deste arquivo)
if exist "%ADS_PS1%" del "%ADS_PS1%" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:ADS_SELF); $a='#PS'+'BEGIN'; $b='#PS'+'END'; $i=$t.IndexOf($a)+$a.Length; $j=$t.IndexOf($b); [IO.File]::WriteAllText($env:ADS_PS1,$t.Substring($i,$j-$i))" >"%OUTF%" 2>&1
call :logout "extrair auxiliar PowerShell" %errorlevel%
if not exist "%ADS_PS1%" goto pf_semps
set "ADS_ACTION=ping"
call :ps
if not errorlevel 1 set "PS_OK=1"
:pf_semps
if "%PS_OK%"=="0" (
    call :say ""
    call :say "  AVISO: o PowerShell auxiliar nao pode ser usado neste computador."
    call :say "  O PATH persistente nao sera corrigido automaticamente (so o PATH desta janela)."
    set /a AVISOS+=1
)
fltmc >nul 2>&1
if not errorlevel 1 set "ELEVADO=1"
>>"%LOG%" echo PowerShell auxiliar disponivel: %PS_OK%  Administrador: %ELEVADO%
if "%ELEVADO%"=="1" (
    call :say ""
    call :say "  Aviso: este programa esta rodando como administrador."
    call :sayvar "  As configuracoes serao gravadas no perfil: " USERPROFILE
)
exit /b 0

:check_net
set "HAS_NET=0"
curl.exe --silent --show-error --head --max-time 15 --output NUL https://github.com >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "curl github.com" %RC%
if "%RC%"=="0" set "HAS_NET=1"
if "%HAS_NET%"=="1" goto net_fim
powershell -NoProfile -Command "try { Invoke-WebRequest -Uri https://github.com -UseBasicParsing -Method Head -TimeoutSec 15 | Out-Null; exit 0 } catch { Write-Output $_.Exception.Message; exit 1 }" >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "powershell acesso github.com" %RC%
if "%RC%"=="0" set "HAS_NET=1"
:net_fim
call :say ""
if "%HAS_NET%"=="1" (
    call :say "Conexao com a internet (github.com): OK"
) else (
    call :say "AVISO: nao foi possivel acessar github.com. Instalacoes, atualizacoes e login serao ignorados."
    call :say "  Causas comuns: sem internet, proxy ou firewall da rede, data e hora do Windows incorretas."
    set /a AVISOS+=1
)
exit /b 0

rem ---------------------------------------------------------------- GIT
:ensure_git
call :say ""
call :say "[1/11] Git para Windows"
call :check_git
if "%GIT_OK%"=="1" goto git_ja
call :merge_path
call :locate_known
call :check_git
if "%GIT_OK%"=="1" goto git_path_antigo
set "FORCE_FLAG="
if "%GIT_EXISTS%"=="1" goto git_quebrado
call :say "  Git nao encontrado. Sera instalado com o winget."
goto git_instalar
:git_quebrado
call :say "  O Git foi encontrado, mas NAO esta funcionando. Resposta do sistema:"
call :showout
call :say "  Sera feita uma reinstalacao."
set "FORCE_FLAG=--force"
:git_instalar
call :install_pkg Git.Git "%FORCE_FLAG%" git
if "%INSTALL_BLOQUEADO%"=="1" exit /b 0
call :check_git
if "%GIT_OK%"=="1" goto git_instalado
call :say "  O Git ainda nao responde nesta janela."
if "%WRC%"=="0" (
    call :say "  A instalacao terminou. A etapa de PATH vai tentar localizar e corrigir."
) else (
    call :say "  A instalacao falhou. Veja as causas provaveis acima e execute este arquivo novamente."
)
exit /b 0
:git_instalado
call :say "  Git instalado e verificado com sucesso."
exit /b 0
:git_ja
call :say "  Git ja instalado e funcionando. Nenhuma instalacao necessaria."
call :sayvar "  Local: " GIT_PATH
exit /b 0
:git_path_antigo
call :say "  O Git ja estava instalado; so faltava a pasta dele no PATH desta janela. Nao sera reinstalado."
exit /b 0

rem ------------------------------------------------------------------ GH
:ensure_gh
call :say ""
call :say "[2/11] GitHub CLI (gh)"
call :check_gh
if "%GH_OK%"=="1" goto gh_ja
call :merge_path
call :locate_known
call :check_gh
if "%GH_OK%"=="1" goto gh_path_antigo
set "FORCE_FLAG="
if "%GH_EXISTS%"=="1" goto gh_quebrado
call :say "  GitHub CLI nao encontrado. Sera instalado com o winget."
goto gh_instalar
:gh_quebrado
call :say "  O GitHub CLI foi encontrado, mas NAO esta funcionando. Resposta do sistema:"
call :showout
call :say "  Sera feita uma reinstalacao."
set "FORCE_FLAG=--force"
:gh_instalar
call :install_pkg GitHub.cli "%FORCE_FLAG%" gh
if "%INSTALL_BLOQUEADO%"=="1" exit /b 0
call :check_gh
if "%GH_OK%"=="1" goto gh_instalado
call :say "  O GitHub CLI ainda nao responde nesta janela."
if "%WRC%"=="0" (
    call :say "  A instalacao terminou. A etapa de PATH vai tentar localizar e corrigir."
) else (
    call :say "  A instalacao falhou. Veja as causas provaveis acima e execute este arquivo novamente."
)
exit /b 0
:gh_instalado
call :say "  GitHub CLI instalado e verificado com sucesso."
exit /b 0
:gh_ja
call :say "  GitHub CLI ja instalado e funcionando. Nenhuma instalacao necessaria."
call :sayvar "  Local: " GH_PATH
exit /b 0
:gh_path_antigo
call :say "  O GitHub CLI ja estava instalado; so faltava a pasta dele no PATH desta janela. Nao sera reinstalado."
exit /b 0

rem ------------------------------------------------------------------ PATH
:ensure_path
call :say ""
call :say "[3/11] PATH do Windows (usuario e sistema verificados separadamente)"
if "%PS_OK%"=="1" goto ep_ps
call :say "  Verificacao detalhada indisponivel (sem PowerShell auxiliar). Usando metodo simples."
call :locate_known
call :check_git
call :check_gh
exit /b 0
:ep_ps
call :path_tool git
call :path_tool gh
exit /b 0

:path_tool
set "ADS_TOOL=%~1"
set "ADS_ACTION=pathfix"
set "ADS_WHERE="
if /i "%~1"=="git" call :check_git
if /i "%~1"=="gh" call :check_gh
if /i "%~1"=="git" if defined GIT_PATH set "ADS_WHERE=%GIT_PATH%"
if /i "%~1"=="gh" if defined GH_PATH set "ADS_WHERE=%GH_PATH%"
if exist "%ADS_OUT%" del "%ADS_OUT%" >nul 2>&1
call :ps
set "PTRC=%errorlevel%"
set "PTRC_%~1=%PTRC%"
call :log "pathfix %~1 codigo %PTRC%"
if "%PTRC%"=="1" set "PATH_MUDOU=1"
if "%PTRC%"=="3" call :say "  AVISO: nao foi possivel corrigir o PATH do usuario automaticamente."
if exist "%ADS_OUT%" for /f "usebackq delims=" %%D in ("%ADS_OUT%") do call :addpath "%%D"
call :merge_path
call :check_%~1
exit /b 0

rem ------------------------------------------------------------------ AUTH
:ensure_auth
call :say ""
call :say "[4/11] Autenticacao no GitHub.com"
if not "%GH_OK%"=="1" goto auth_skip
if not "%GIT_OK%"=="1" goto auth_skip
gh auth status -h github.com >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh auth status" %RC%
if "%RC%"=="0" goto auth_ok
call :say "  Voce ainda nao esta conectado ao GitHub (ou o login expirou). Resposta do gh:"
call :showout
if "%HAS_NET%"=="0" goto auth_nonet
call :say "  Vamos fazer o login pelo navegador. Siga as instrucoes que vao aparecer:"
call :say "    1. Quando aparecer um codigo (ex.: ABCD-1234), copie-o."
call :say "    2. Pressione ENTER para abrir o navegador."
call :say "    3. Cole o codigo no site do GitHub e autorize."
call :say "  Sua senha NUNCA e digitada nesta janela."
call :backup_gitconfig
if errorlevel 1 call :say "  AVISO: seguindo com o login mesmo sem o backup do .gitconfig."
call :say ""
gh auth login --hostname github.com --git-protocol https --web
set "RC=%errorlevel%"
call :log "gh auth login (interativo) codigo %RC%"
gh auth status -h github.com >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh auth status apos o login" %RC%
if "%RC%"=="0" goto auth_ok_novo
call :say ""
call :say "  FALHA: o login nao foi concluido (ou nao pode ser confirmado). Resposta do gh:"
call :showout
call :say "  Causas comuns: o codigo nao foi colado no navegador, a autorizacao foi cancelada,"
call :say "  o navegador nao abriu (copie o endereco mostrado e abra manualmente) ou a data e a"
call :say "  hora do Windows estao incorretas."
call :say "  O que fazer: execute este arquivo novamente ou, no terminal, o comando  gh auth login"
exit /b 0
:auth_ok_novo
call :say "  Login concluido e verificado com gh auth status."
set "AUTH_OK=1"
call :auth_scopes
exit /b 0
:auth_ok
call :say "  Voce ja esta conectado ao GitHub. Nenhum novo login necessario."
call :showout
set "AUTH_OK=1"
call :auth_scopes
exit /b 0
:auth_skip
call :say "  Etapa ignorada: Git e/ou GitHub CLI nao estao funcionando (veja as etapas 1 a 3)."
exit /b 0
:auth_nonet
call :say "  Sem acesso a internet nao e possivel fazer o login agora."
call :say "  Conecte-se e execute este arquivo novamente."
exit /b 0

rem  scopes_read : le os escopos do token em gh auth status (SC_KNOWN, SC_REPO, SC_ORG)
:scopes_read
set "SC_KNOWN=0"
set "SC_REPO=0"
set "SC_ORG=0"
gh auth status -h github.com >"%OUTF%" 2>&1
findstr /i /c:"Token scopes" "%OUTF%" >"%TMPS%" 2>nul
if errorlevel 1 exit /b 0
set "SC_KNOWN=1"
findstr /c:"'repo'" "%TMPS%" >nul 2>&1 && set "SC_REPO=1"
findstr /c:"'read:org'" /c:"'write:org'" /c:"'admin:org'" "%TMPS%" >nul 2>&1 && set "SC_ORG=1"
exit /b 0

rem  auth_scopes : o Classroom 50 usa os escopos repo e read:org (gh auth login ja pede ambos)
:auth_scopes
call :scopes_read
if "%SC_KNOWN%"=="0" exit /b 0
if "%SC_REPO%%SC_ORG%"=="11" exit /b 0
call :say "  O login atual nao tem todas as permissoes que o Classroom 50 usa (repo e read:org)."
if "%HAS_NET%"=="0" exit /b 0
call :say "  Solicitando as permissoes pelo navegador (mesmo fluxo do login):"
gh auth refresh -h github.com -s repo -s read:org
set "RC=%errorlevel%"
call :log "gh auth refresh codigo %RC%"
call :scopes_read
exit /b 0

rem  backup_gitconfig : copia os arquivos de configuracao global do Git (uma vez por execucao)
:backup_gitconfig
if exist "%MARK%" exit /b 0
set "BK_ERRO=0"
if exist "%USERPROFILE%\.gitconfig" call :bk_copy "%USERPROFILE%\.gitconfig" "%BKP%"
if exist "%USERPROFILE%\.config\git\config" call :bk_copy "%USERPROFILE%\.config\git\config" "%BKP%.xdg"
if defined HOME if /i not "%HOME%"=="%USERPROFILE%" if exist "%HOME%\.gitconfig" call :bk_copy "%HOME%\.gitconfig" "%BKP%.home"
if "%BK_ERRO%"=="1" exit /b 1
>"%MARK%" echo 1
if exist "%BKP%" call :sayvar "  Backup do .gitconfig salvo em: " BKP
exit /b 0

:bk_copy
copy "%~1" "%~2" >"%OUTF%" 2>&1
if exist "%~2" exit /b 0
set "BK_ERRO=1"
call :say "  FALHA ao salvar o backup do .gitconfig. Nenhuma configuracao sera alterada. Detalhe:"
call :showout
exit /b 0

rem  logout "descricao" codigo : grava no log a saida capturada (sem tokens)
:logout
>>"%LOG%" echo(  $ %~1  [codigo %~2]
if not exist "%OUTF%" exit /b 0
findstr /v /i /r /c:"gh[opsur]_" /c:"github_pat_" /c:"Token:" "%OUTF%" >>"%LOG%" 2>&1
exit /b 0

rem  showout : mostra no console a saida capturada (sem tokens)
:showout
if not exist "%OUTF%" exit /b 0
findstr /v /i /r /c:"gh[opsur]_" /c:"github_pat_" /c:"Token:" "%OUTF%"
exit /b 0

:item
if /i "%~1"=="OK" set /a OKS+=1
if /i "%~1"=="AVISO" set /a AVISOS+=1
if /i "%~1"=="FALHA" set /a FALHAS+=1
call :say "  [%~1] %~2"
exit /b 0

rem  itemvar STATUS "texto" NOME_DA_VARIAVEL  (seguro para caminhos com caracteres especiais)
:itemvar
if /i "%~1"=="OK" set /a OKS+=1
if /i "%~1"=="AVISO" set /a AVISOS+=1
if /i "%~1"=="FALHA" set /a FALHAS+=1
setlocal EnableDelayedExpansion
echo(  [%~1] %~2!%~3!
>>"%LOG%" echo(  [%~1] %~2!%~3!
endlocal
exit /b 0

:say
echo(%~1
>>"%LOG%" echo(%~1
exit /b 0

:sayvar
setlocal EnableDelayedExpansion
echo(%~1!%~2!
>>"%LOG%" echo(%~1!%~2!
endlocal
exit /b 0

:log
>>"%LOG%" echo(%~1
exit /b 0


rem ======================================================================
rem  AUXILIARES DE DIAGNOSTICO E INSTALACAO
rem ======================================================================

rem  ps : executa o auxiliar PowerShell (ADS_ACTION define a acao); devolve o codigo de saida dele
:ps
if not exist "%ADS_PS1%" exit /b 9
powershell -NoProfile -ExecutionPolicy Bypass -Command "$global:ADS_RC=9; & ([scriptblock]::Create([IO.File]::ReadAllText($env:ADS_PS1))); exit $global:ADS_RC"
exit /b %errorlevel%

rem  merge_path : acrescenta ao PATH DESTA janela as entradas do PATH persistente que faltam (nada e removido)
:merge_path
if not "%PS_OK%"=="1" exit /b 0
if exist "%ADS_OUT%" del "%ADS_OUT%" >nul 2>&1
set "ADS_ACTION=procpath"
call :ps
if not exist "%ADS_OUT%" exit /b 0
for /f "usebackq delims=" %%P in ("%ADS_OUT%") do set "PATH=%%P"
del "%ADS_OUT%" >nul 2>&1
exit /b 0

rem  addpath "pasta" : acrescenta a pasta ao PATH desta janela, se ainda nao estiver la
:addpath
set "AP=%~1"
if not defined AP exit /b 0
if not exist "%AP%\" exit /b 0
setlocal EnableDelayedExpansion
set "CHK=;!PATH!;"
set "CHK2=!CHK:;%AP%;=!"
if not "!CHK2!"=="!CHK!" (endlocal & exit /b 0)
endlocal & set "PATH=%PATH%;%AP%"
exit /b 0

rem  locate_known : procura os executaveis nas pastas padrao e as coloca no PATH desta janela
:locate_known
for %%D in ("%ProgramFiles%\Git\cmd" "%ProgramFiles(x86)%\Git\cmd" "%LOCALAPPDATA%\Programs\Git\cmd") do if exist "%%~D\git.exe" set "GIT_EXISTS=1" & call :addpath "%%~D"
for %%D in ("%ProgramFiles%\GitHub CLI" "%ProgramFiles(x86)%\GitHub CLI" "%LOCALAPPDATA%\Programs\GitHub CLI") do if exist "%%~D\gh.exe" set "GH_EXISTS=1" & call :addpath "%%~D"
exit /b 0

rem  check_git : GIT_OK=1 somente se o comando git e reconhecido E responde a git --version
:check_git
set "GIT_OK=0"
set "GIT_PATH="
set "GIT_VER="
where git >"%OUTF%" 2>&1
if errorlevel 1 exit /b 0
set "GIT_EXISTS=1"
for /f "usebackq delims=" %%P in ("%OUTF%") do if not defined GIT_PATH set "GIT_PATH=%%P"
git --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "git --version" %RC%
if not "%RC%"=="0" exit /b 0
for /f "usebackq delims=" %%V in ("%OUTF%") do if not defined GIT_VER set "GIT_VER=%%V"
set "GIT_OK=1"
exit /b 0

rem  check_gh : GH_OK=1 somente se o comando gh e reconhecido E responde a gh --version
:check_gh
set "GH_OK=0"
set "GH_PATH="
set "GH_VER="
where gh >"%OUTF%" 2>&1
if errorlevel 1 exit /b 0
set "GH_EXISTS=1"
for /f "usebackq delims=" %%P in ("%OUTF%") do if not defined GH_PATH set "GH_PATH=%%P"
gh --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh --version" %RC%
if not "%RC%"=="0" exit /b 0
for /f "usebackq delims=" %%V in ("%OUTF%") do if not defined GH_VER set "GH_VER=%%V"
set "GH_OK=1"
exit /b 0

:check_winget
if "%WINGET_CHECKED%"=="1" exit /b 0
set "WINGET_CHECKED=1"
set "WINGET_OK=0"
winget --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "winget --version" %RC%
if "%RC%"=="0" set "WINGET_OK=1"
exit /b 0

rem  install_pkg ID [--force] nome : instala com o winget (WRC = codigo do winget; INSTALL_BLOQUEADO=1 se nem tentou)
:install_pkg
set "INSTALL_BLOQUEADO=0"
set "WRC=-1"
call :check_winget
if "%WINGET_OK%"=="1" goto ip_net
call :say "  FALHA: o winget (Gerenciador de Pacotes do Windows) nao esta disponivel neste computador."
call :say "  Como resolver:"
call :say "    1. Abra a Microsoft Store, procure por Instalador de Aplicativo (App Installer) e instale ou atualize."
call :say "       Atalho: ms-windows-store://pdp/?productid=9NBLGGH4NNS1"
call :say "    2. Rode o Windows Update e execute este arquivo novamente."
call :say "    3. Alternativa manual: instale o Git em https://git-scm.com/download/win"
call :say "       e o GitHub CLI em https://cli.github.com e execute este arquivo novamente."
set "INSTALL_BLOQUEADO=1"
exit /b 0
:ip_net
if "%HAS_NET%"=="1" goto ip_run
call :say "  Sem acesso a github.com: a instalacao nao sera tentada agora."
call :say "  Conecte-se a internet (ou verifique proxy e firewall) e execute este arquivo novamente."
set "INSTALL_BLOQUEADO=1"
exit /b 0
:ip_run
set "WARGS=--id %~1 --exact --source winget --silent --accept-package-agreements --accept-source-agreements"
if not "%~2"=="" set "WARGS=%WARGS% %~2"
call :sayvar "  Executando: winget install " WARGS
call :say "  Se o Windows pedir permissao de administrador (UAC), e o instalador do programa: aceite."
winget install %WARGS%
set "WRC=%errorlevel%"
call :log "winget install %~1 codigo %WRC%"
call :ip_okcode
if "%IP_OK%"=="1" goto ip_fim
if "%ELEVADO%"=="1" goto ip_falha
call :say "  A instalacao padrao falhou (codigo %WRC%). Tentando instalar so para o seu usuario, sem administrador..."
winget install %WARGS% --scope user
set "WRC=%errorlevel%"
call :log "winget install %~1 --scope user codigo %WRC%"
call :ip_okcode
if "%IP_OK%"=="1" goto ip_fim
:ip_falha
call :say "  O winget retornou o codigo %WRC%. Causas provaveis:"
call :say "    - a janela de permissao (UAC) foi recusada, ou este usuario nao e administrador;"
call :say "    - sem internet, proxy ou firewall bloqueando github.com, ou data e hora incorretas;"
call :say "    - outra instalacao em andamento (feche instaladores abertos e tente de novo);"
call :say "    - antivirus bloqueando o instalador, ou pouco espaco em disco."
:ip_fim
call :merge_path
call :locate_known
exit /b 0

:ip_okcode
set "IP_OK=0"
if "%WRC%"=="0" set "IP_OK=1" & set "INSTALOU=1"
if "%WRC%"=="-1978335189" set "IP_OK=1"
exit /b 0

rem ======================================================================
rem  [5/11] EXTENSAO gh-student
rem ======================================================================

rem  ext_listed : EXT_FOUND=1 se gh extension list mostra a extensao (saida fica em OUTF)
:ext_listed
set "EXT_FOUND=0"
gh extension list >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh extension list" %RC%
if not "%RC%"=="0" exit /b 0
findstr /i /c:"foundation50/gh-student" /c:"gh student" "%OUTF%" >nul 2>&1 && set "EXT_FOUND=1"
exit /b 0

rem  ext_help : testa gh student --help e identifica os subcomandos pela propria ajuda
:ext_help
set "EXT_HELP_OK=0"
set "EXT_ACCEPT=0"
set "EXT_SUBMIT=0"
gh student --help >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh student --help" %RC%
if not "%RC%"=="0" exit /b 0
set "EXT_HELP_OK=1"
findstr /i /c:"accept" "%OUTF%" >nul 2>&1 && set "EXT_ACCEPT=1"
findstr /i /c:"submit" "%OUTF%" >nul 2>&1 && set "EXT_SUBMIT=1"
exit /b 0

:ensure_ext
call :say ""
call :say "[5/11] Extensao gh-student (foundation50/gh-student)"
if not "%GH_OK%"=="1" goto ext_skip
if not "%GIT_OK%"=="1" goto ext_skip
call :ext_listed
if "%EXT_FOUND%"=="1" goto ext_presente
if "%HAS_NET%"=="1" goto ext_inst_go
call :say "  Extensao nao instalada e sem acesso a github.com. Conecte-se e execute este arquivo novamente."
exit /b 0
:ext_inst_go
call :say "  Extensao nao encontrada. Instalando: gh extension install foundation50/gh-student"
gh extension install foundation50/gh-student >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh extension install foundation50/gh-student" %RC%
call :showout
call :ext_listed
if "%EXT_FOUND%"=="1" goto ext_testar
call :say "  FALHA: a extensao nao aparece em gh extension list apos a instalacao."
call :say "  Causas provaveis: sem login no GitHub (etapa 4), rede ou proxy bloqueando github.com,"
call :say "  antivirus bloqueando o programa, ou uma pasta antiga gh-student em"
call :say "  AppData Local GitHub CLI extensions atrapalhando a instalacao."
call :say "  O que fazer: resolva o ponto acima e execute este arquivo novamente."
exit /b 0
:ext_presente
call :say "  Extensao ja instalada."
if "%HAS_NET%"=="0" goto ext_testar
call :say "  Verificando atualizacoes: gh extension upgrade gh-student"
gh extension upgrade gh-student >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh extension upgrade gh-student" %RC%
if "%RC%"=="0" goto ext_up_ok
findstr /i /c:"up to date" /c:"already" /c:"no extensions" "%OUTF%" >nul 2>&1 && goto ext_up_ok
call :say "  AVISO: nao foi possivel verificar atualizacao agora. Isso NAO significa que a extensao"
call :say "  esteja quebrada: ela sera testada a seguir. Resposta do gh:"
call :showout
set /a AVISOS+=1
goto ext_testar
:ext_up_ok
call :say "  Extensao atualizada ou ja na versao mais recente."
:ext_testar
call :ext_help
if "%EXT_HELP_OK%"=="1" goto ext_ajuda_ok
call :say "  A extensao esta instalada, mas o comando gh student --help falhou. Resposta:"
call :showout
if "%HAS_NET%"=="0" exit /b 0
call :say "  Tentando reparar (baixando de novo o programa): gh extension upgrade gh-student --force"
gh extension upgrade gh-student --force >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh extension upgrade gh-student --force" %RC%
call :ext_help
if "%EXT_HELP_OK%"=="1" goto ext_ajuda_ok
call :say "  FALHA: a extensao continua sem responder. Nada foi removido."
call :say "  Se quiser reinstalar manualmente, execute no terminal, nesta ordem:"
call :say "    gh extension remove gh-student"
call :say "    gh extension install foundation50/gh-student"
exit /b 0
:ext_ajuda_ok
call :say "  A extensao responde ao comando gh student --help."
if "%EXT_ACCEPT%%EXT_SUBMIT%"=="11" goto ext_cmds_ok
call :say "  AVISO: a ajuda desta versao nao menciona accept e/ou submit. Confira com gh student --help."
set /a AVISOS+=1
exit /b 0
:ext_cmds_ok
call :say "  Subcomandos accept e submit identificados na ajuda da extensao."
exit /b 0
:ext_skip
call :say "  Etapa ignorada: Git e/ou GitHub CLI nao estao funcionando (veja as etapas 1 a 3)."
exit /b 0

rem ======================================================================
rem  [6/11] CONFIGURACOES DO GIT
rem ======================================================================

rem  cfg_get chave VARIAVEL : le o valor efetivo (qualquer escopo); VARIAVEL fica indefinida se ausente
:cfg_get
set "%~2="
git config --get %~1 >"%TMPV%" 2>"%OUTF%"
set "CGRC=%errorlevel%"
if "%CGRC%"=="0" goto cg_ler
if "%CGRC%"=="1" exit /b 0
call :logout "git config --get %~1" %CGRC%
call :say "  AVISO: nao foi possivel ler a configuracao %~1. Detalhe:"
call :showout
set /a AVISOS+=1
exit /b 0
:cg_ler
for /f "usebackq delims=" %%V in ("%TMPV%") do if not defined %~2 set "%~2=%%V"
exit /b 0

rem  cfg_set chave VARIAVEL : grava no ESCOPO GLOBAL o conteudo da VARIAVEL (seguro para caracteres especiais)
:cfg_set
setlocal EnableDelayedExpansion
git config --global %~1 "!%~2!" >"%OUTF%" 2>&1
set "CRC=!errorlevel!"
endlocal & set "CFG_RC=%CRC%"
call :logout "git config --global %~1" %CFG_RC%
if not "%CFG_RC%"=="0" call :say "  FALHA ao gravar %~1. Detalhe:"
if not "%CFG_RC%"=="0" call :showout
if "%CFG_RC%"=="0" set "CFG_ALTEROU=1"
exit /b 0

rem  valida entrada IN (nome): nao vazio e sem aspas
:cfg_valida_nome
setlocal EnableDelayedExpansion
set "T=!IN: =!"
if "!T!"=="" endlocal & exit /b 1
set "T=!IN:"=!"
if not "!T!"=="!IN!" endlocal & exit /b 1
endlocal & exit /b 0

rem  valida entrada IN (e-mail): sem aspas, sem espacos, com arroba e ponto
:cfg_valida_email
setlocal EnableDelayedExpansion
if "!IN!"=="" endlocal & exit /b 1
set "T=!IN:"=!"
if not "!T!"=="!IN!" endlocal & exit /b 1
set "T=!IN: =!"
if not "!T!"=="!IN!" endlocal & exit /b 1
set "T=!IN:@=!"
if "!T!"=="!IN!" endlocal & exit /b 1
set "T=!IN:.=!"
if "!T!"=="!IN!" endlocal & exit /b 1
endlocal & exit /b 0

:cfg_pedir_nome
set "TRIES=0"
:pn_loop
set /a TRIES+=1
set "IN="
call :say ""
set /p "IN=  Digite seu NOME COMPLETO (como aparece na turma): "
call :cfg_valida_nome
if not errorlevel 1 goto pn_gravar
call :say "  Valor invalido (vazio ou com aspas). Tente novamente."
if %TRIES% LSS 3 goto pn_loop
call :say "  AVISO: user.name NAO foi configurado. Execute este arquivo novamente."
exit /b 0
:pn_gravar
set "GN=%IN%"
call :cfg_set user.name GN
exit /b 0

:cfg_pedir_email
set "TRIES=0"
:pe_loop
set /a TRIES+=1
set "IN="
call :say ""
call :say "  Use o MESMO e-mail da sua conta do GitHub (ou o e-mail noreply que o GitHub mostra em"
call :say "  Settings, Emails). Assim seus commits aparecem ligados a voce."
set /p "IN=  Digite seu E-MAIL: "
call :cfg_valida_email
if not errorlevel 1 goto pe_gravar
call :say "  E-mail invalido (precisa ter arroba e ponto, sem espacos). Tente novamente."
if %TRIES% LSS 3 goto pe_loop
call :say "  AVISO: user.email NAO foi configurado. Execute este arquivo novamente."
exit /b 0
:pe_gravar
set "GE=%IN%"
call :cfg_set user.email GE
exit /b 0

:ensure_gitcfg
call :say ""
call :say "[6/11] Configuracoes globais do Git"
if "%GIT_OK%"=="1" goto cfg_inicio
call :say "  Etapa ignorada: o Git nao esta funcionando (veja a etapa 1)."
exit /b 0
:cfg_inicio
set "CFG_ALTEROU=0"
call :cfg_get user.name GN
call :cfg_get user.email GE
call :cfg_get init.defaultBranch IB
call :cfg_get core.autocrlf CRLF
call :cfg_get credential.helper CH
if defined GN call :say "  user.name ja configurado (valor preservado)."
if defined GE call :sayvar "  user.email ja configurado (preservado): " GE
if defined IB call :sayvar "  init.defaultBranch ja configurado: " IB
if defined CRLF call :sayvar "  core.autocrlf ja configurado: " CRLF
if defined CH call :sayvar "  credential.helper ja configurado: " CH
set "NEED=0"
if not defined GN set "NEED=1"
if not defined GE set "NEED=1"
if not defined IB set "NEED=1"
if not defined CRLF set "NEED=1"
if not defined CH if "%AUTH_OK%"=="1" set "NEED=1"
if "%NEED%"=="0" goto cfg_fim
call :say ""
call :say "  Ha configuracoes ausentes. Antes de alterar qualquer coisa sera feito um backup."
call :backup_gitconfig
if errorlevel 1 goto cfg_semback
if defined GN if defined GE goto cfg_pedidos_ok
call :say ""
call :say "  O Git precisa do seu nome e e-mail para identificar os seus commits."
if not defined GN call :cfg_pedir_nome
if not defined GE call :cfg_pedir_email
:cfg_pedidos_ok
if defined IB goto cfg_ib_ok
set "V_MAIN=main"
call :cfg_set init.defaultBranch V_MAIN
if "%CFG_RC%"=="0" call :say "  init.defaultBranch definido como main (nome de branch usado pelo GitHub)."
:cfg_ib_ok
if defined CRLF goto cfg_crlf_ok
set "V_TRUE=true"
call :cfg_set core.autocrlf V_TRUE
if "%CFG_RC%"=="0" call :say "  core.autocrlf definido como true (padrao recomendado no Windows)."
:cfg_crlf_ok
if defined CH goto cfg_ch_ok
if not "%AUTH_OK%"=="1" goto cfg_ch_ok
call :say "  Nenhum credential.helper encontrado. Executando: gh auth setup-git"
gh auth setup-git >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh auth setup-git" %RC%
if not "%RC%"=="0" call :showout
:cfg_ch_ok
goto cfg_fim
:cfg_semback
call :say "  FALHA: sem o backup, nenhuma configuracao sera alterada."
call :say "  Resolva o erro acima (permissao ou disco cheio) e execute este arquivo novamente."
:cfg_fim
if "%CFG_ALTEROU%"=="1" call :say "  Configuracoes gravadas. Elas serao conferidas nos testes finais."
exit /b 0

rem ======================================================================
rem  [7/11] PASTA DOS LABORATORIOS
rem ======================================================================

rem  test_write : LD_WRITE=1 se um arquivo de teste (nosso, com nome unico) pode ser criado na pasta
:test_write
set "LD_WRITE=0"
set "LDT=%LABDIR%\.ads_teste_gravacao_%STAMP%.tmp"
>"%LDT%" echo teste
if exist "%LDT%" set "LD_WRITE=1"
if exist "%LDT%" del "%LDT%" >nul 2>&1
exit /b 0

:ensure_labdir
call :say ""
call :say "[7/11] Pasta dos laboratorios"
call :sayvar "  Caminho: " LABDIR
if exist "%LABDIR%\" goto ld_existe
if exist "%LABDIR%" goto ld_arquivo
mkdir "%LABDIR%" >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "mkdir Laboratorios" %RC%
if exist "%LABDIR%\" goto ld_criada
call :say "  FALHA ao criar a pasta. Detalhe:"
call :showout
call :say "  Causas provaveis: sem permissao no perfil do usuario, disco cheio ou bloqueio do antivirus."
call :say "  O que fazer: crie a pasta Laboratorios manualmente na sua pasta de usuario."
exit /b 0
:ld_criada
call :say "  Pasta criada."
goto ld_teste
:ld_existe
call :say "  A pasta ja existe. O conteudo foi preservado (nada e apagado nem sobrescrito)."
goto ld_teste
:ld_arquivo
call :say "  FALHA: ja existe um ARQUIVO (nao uma pasta) com o nome Laboratorios nesse caminho."
call :say "  O que fazer: renomeie esse arquivo e execute este arquivo novamente. Nada foi alterado."
exit /b 0
:ld_teste
call :test_write
if "%LD_WRITE%"=="1" goto ld_grava_ok
call :say "  AVISO: nao foi possivel gravar na pasta. Verifique as permissoes dela."
exit /b 0
:ld_grava_ok
call :say "  Teste de gravacao na pasta: OK."
exit /b 0

rem ======================================================================
rem  [8/11] PYTHON
rem ======================================================================

rem  check_python : PY_OK=1 somente se "python" (ou, na falta dele, "py -3") responde a --version.
rem  O atalho falso do Python na Microsoft Store NAO conta como Python instalado.
:check_python
set "PY_OK=0"
set "PY_CMD="
set "PY_VER="
python --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "python --version" %RC%
if not "%RC%"=="0" goto cp_launcher
findstr /b /c:"Python " "%OUTF%" >nul 2>&1
if errorlevel 1 goto cp_launcher
for /f "usebackq delims=" %%V in ("%OUTF%") do if not defined PY_VER set "PY_VER=%%V"
set "PY_CMD=python"
set "PY_OK=1"
set "PY_EXISTS=1"
exit /b 0
:cp_launcher
py -3 --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "py -3 --version" %RC%
if not "%RC%"=="0" exit /b 0
findstr /b /c:"Python " "%OUTF%" >nul 2>&1
if errorlevel 1 exit /b 0
for /f "usebackq delims=" %%V in ("%OUTF%") do if not defined PY_VER set "PY_VER=%%V"
set "PY_CMD=py -3"
set "PY_OK=1"
set "PY_EXISTS=1"
exit /b 0

rem  locate_python : procura o Python nas pastas padrao e as coloca no PATH desta janela
:locate_python
for %%D in ("%LOCALAPPDATA%\Programs\Python\%PY_DIRNAME%" "%ProgramFiles%\%PY_DIRNAME%") do if exist "%%~D\python.exe" set "PY_EXISTS=1" & call :addpath "%%~D"
for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*") do if exist "%%~D\python.exe" set "PY_EXISTS=1" & call :addpath "%%~D"
for %%D in ("%LOCALAPPDATA%\Programs\Python\Launcher") do if exist "%%~D\py.exe" call :addpath "%%~D"
exit /b 0

rem  py_pip : PIP_OK=1 se o pip responde (tenta reparar com ensurepip, que e local e nao apaga nada)
:py_pip
set "PIP_OK=0"
set "PIP_VER="
%PY_CMD% -m pip --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "python -m pip --version" %RC%
if "%RC%"=="0" goto pip_ler
call :say "  O pip nao respondeu. Tentando reparar: python -m ensurepip --upgrade"
%PY_CMD% -m ensurepip --upgrade >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "python -m ensurepip --upgrade" %RC%
%PY_CMD% -m pip --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "python -m pip --version (apos ensurepip)" %RC%
if not "%RC%"=="0" exit /b 0
:pip_ler
for /f "usebackq delims=" %%V in ("%OUTF%") do if not defined PIP_VER set "PIP_VER=%%V"
set "PIP_OK=1"
exit /b 0

rem  path_python : corrige o PATH persistente do usuario para o Python (so acrescenta, com backup)
:path_python
if not "%PS_OK%"=="1" exit /b 0
set "ADS_TOOL=python"
set "ADS_ACTION=pathfix"
set "ADS_WHERE="
if "%PY_CMD%"=="python" where python >"%OUTF%" 2>&1
if "%PY_CMD%"=="python" for /f "usebackq delims=" %%P in ("%OUTF%") do if not defined ADS_WHERE set "ADS_WHERE=%%P"
if exist "%ADS_OUT%" del "%ADS_OUT%" >nul 2>&1
call :ps
set "PTRC=%errorlevel%"
set "PTRC_python=%PTRC%"
call :log "pathfix python codigo %PTRC%"
if "%PTRC%"=="1" set "PATH_MUDOU=1"
if "%PTRC%"=="3" call :say "  AVISO: nao foi possivel corrigir o PATH do usuario automaticamente."
if exist "%ADS_OUT%" for /f "usebackq delims=" %%D in ("%ADS_OUT%") do call :addpath "%%D"
call :merge_path
call :check_python
exit /b 0

:ensure_python
call :say ""
call :say "[8/11] Python"
call :check_python
if "%PY_OK%"=="1" goto py_ja
call :merge_path
call :locate_python
call :check_python
if "%PY_OK%"=="1" goto py_path_antigo
set "FORCE_FLAG="
if "%PY_EXISTS%"=="1" goto py_quebrado
where python >"%OUTF%" 2>&1
findstr /i /c:"\WindowsApps\" "%OUTF%" >nul 2>&1
if not errorlevel 1 call :say "  O comando python atual e so o atalho da Microsoft Store (nao e o Python de verdade)."
call :sayvar "  Python nao encontrado. Sera instalado com o winget: " PY_ID
goto py_instalar
:py_quebrado
call :say "  O Python foi encontrado, mas NAO esta funcionando. Resposta do sistema:"
call :showout
call :say "  Sera feita uma reinstalacao."
set "FORCE_FLAG=--force"
:py_instalar
call :install_pkg %PY_ID% "%FORCE_FLAG%" python
if "%INSTALL_BLOQUEADO%"=="1" exit /b 0
call :merge_path
call :locate_python
call :check_python
if "%PY_OK%"=="1" goto py_instalado
call :say "  O Python ainda nao responde nesta janela."
if "%WRC%"=="0" (
    call :say "  A instalacao terminou. Feche e abra o terminal e execute este arquivo novamente."
) else (
    call :say "  A instalacao falhou. Veja as causas provaveis acima e execute este arquivo novamente."
)
exit /b 0
:py_instalado
call :say "  Python instalado e verificado com sucesso."
goto py_depois
:py_ja
call :say "  Python ja instalado e funcionando. Nenhuma instalacao necessaria."
goto py_depois
:py_path_antigo
call :say "  O Python ja estava instalado; so faltava a pasta dele no PATH desta janela. Nao sera reinstalado."
:py_depois
call :path_python
call :sayvar "  Versao: " PY_VER
call :sayvar "  Comando usado por este programa: " PY_CMD
call :py_pip
if "%PIP_OK%"=="1" call :sayvar "  pip: " PIP_VER
if not "%PIP_OK%"=="1" call :say "  AVISO: o pip nao esta respondendo (sera apontado no relatorio final)."
exit /b 0

rem ======================================================================
rem  [9/11] VISUAL STUDIO CODE E EXTENSOES PYTHON
rem ======================================================================

rem  check_code : CODE_OK=1 somente se o comando code responde a --version.
rem  Atencao: code e um arquivo .cmd, entao e SEMPRE chamado com "call" (sem isso o programa terminaria).
:check_code
set "CODE_OK=0"
set "CODE_VER="
call code --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "code --version" %RC%
if not "%RC%"=="0" exit /b 0
findstr /r /b /c:"[0-9][0-9]*\.[0-9]" "%OUTF%" >nul 2>&1
if errorlevel 1 exit /b 0
for /f "usebackq delims=" %%V in ("%OUTF%") do if not defined CODE_VER set "CODE_VER=%%V"
set "CODE_OK=1"
exit /b 0

rem  locate_code : procura a pasta bin do VS Code e a coloca no PATH desta janela
:locate_code
for %%D in ("%LOCALAPPDATA%\Programs\Microsoft VS Code\bin" "%ProgramFiles%\Microsoft VS Code\bin" "%ProgramFiles(x86)%\Microsoft VS Code\bin") do if exist "%%~D\code.cmd" set "CODE_EXISTS=1" & call :addpath "%%~D"
exit /b 0

rem  vsc_has ID : VSC_HAS=1 se a extensao esta instalada no VS Code
:vsc_has
set "VSC_HAS=0"
call code --list-extensions >"%TMPV%" 2>&1
findstr /i /x /c:"%~1" "%TMPV%" >nul 2>&1
if not errorlevel 1 set "VSC_HAS=1"
exit /b 0

rem  vsc_ext_one ID : instala a extensao se ainda nao estiver instalada
:vsc_ext_one
call :vsc_has %~1
if "%VSC_HAS%"=="1" goto veo_ja
call :say "  Instalando a extensao %~1 ..."
call code --install-extension %~1 >"%TMPS%" 2>&1
set "RC=%errorlevel%"
>>"%LOG%" echo(  $ code --install-extension %~1  [codigo %RC%]
type "%TMPS%" >>"%LOG%" 2>&1
call :vsc_has %~1
if "%VSC_HAS%"=="1" goto veo_ok
call :say "  AVISO: nao foi possivel instalar a extensao %~1. Resposta do VS Code:"
type "%TMPS%"
call :say "  O que fazer: verifique a internet e instale pelo VS Code, na aba Extensoes (Ctrl+Shift+X)."
exit /b 0
:veo_ok
call :say "  Extensao %~1 instalada."
exit /b 0
:veo_ja
call :say "  Extensao %~1 ja instalada."
exit /b 0

:ensure_vscode
call :say ""
call :say "[9/11] Visual Studio Code e extensao Python"
call :check_code
if "%CODE_OK%"=="1" goto vsc_ja
call :merge_path
call :locate_code
call :check_code
if "%CODE_OK%"=="1" goto vsc_path_antigo
set "FORCE_FLAG="
if "%CODE_EXISTS%"=="1" goto vsc_quebrado
call :say "  VS Code nao encontrado. Sera instalado com o winget."
goto vsc_instalar
:vsc_quebrado
call :say "  O VS Code foi encontrado, mas o comando code NAO esta funcionando. Resposta do sistema:"
call :showout
call :say "  Sera feita uma reinstalacao."
set "FORCE_FLAG=--force"
:vsc_instalar
call :install_pkg Microsoft.VisualStudioCode "%FORCE_FLAG%" vscode
if "%INSTALL_BLOQUEADO%"=="1" exit /b 0
call :merge_path
call :locate_code
call :check_code
if "%CODE_OK%"=="1" goto vsc_instalado
call :say "  O comando code ainda nao responde nesta janela."
if "%WRC%"=="0" (
    call :say "  A instalacao terminou. Feche e abra o terminal e execute este arquivo novamente."
) else (
    call :say "  A instalacao falhou. Veja as causas provaveis acima e execute este arquivo novamente."
)
exit /b 0
:vsc_instalado
call :say "  VS Code instalado e verificado com sucesso."
goto vsc_ext
:vsc_ja
call :say "  VS Code ja instalado e funcionando. Nenhuma instalacao necessaria."
goto vsc_ext
:vsc_path_antigo
call :say "  O VS Code ja estava instalado; so faltava a pasta dele no PATH desta janela. Nao sera reinstalado."
:vsc_ext
call :sayvar "  Versao: " CODE_VER
call :vsc_ext_one ms-python.python
call :vsc_ext_one ms-python.vscode-pylance
exit /b 0

rem ======================================================================
rem  [10/11] AMBIENTE PYTHON PARA O VS CODE (venv de exemplo + PowerShell)
rem ======================================================================
:ensure_pyenv
call :say ""
call :say "[10/11] Ambiente Python para o VS Code"
if "%PY_OK%"=="1" goto pye_inicio
call :say "  Etapa ignorada: o Python nao esta funcionando (veja a etapa 8)."
exit /b 0
:pye_inicio
call :pye_policy
if "%CRIAR_EXEMPLO%"=="0" exit /b 0
call :pye_projeto
exit /b 0

rem  pye_policy : o PowerShell, por padrao, bloqueia a ativacao do .venv (Activate.ps1).
rem  Ajusta SOMENTE o escopo do usuario atual para RemoteSigned, e somente se hoje estiver bloqueado.
:pye_policy
set "EP_RC=-1"
if "%PS_OK%"=="1" goto pye_pol_ps
call :say "  Politica de execucao do PowerShell nao verificada (sem PowerShell auxiliar)."
exit /b 0
:pye_pol_ps
call :say "  Verificando se o PowerShell permite ativar ambientes virtuais (.venv)..."
set "ADS_ACTION=execpol"
call :ps
set "EP_RC=%errorlevel%"
call :log "execpol codigo %EP_RC%"
exit /b 0

rem  pye_projeto : cria (so se nao existirem) a pasta, o ola.py, o .vscode\settings.json e o .venv
:pye_projeto
call :sayvar "  Projeto de exemplo: " PYDIR
if exist "%PYDIR%" if not exist "%PYDIR%\" goto pye_arquivo
if exist "%PYDIR%\" goto pye_dir_ok
mkdir "%PYDIR%" >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "mkdir projeto de exemplo" %RC%
if exist "%PYDIR%\" goto pye_dir_ok
call :say "  FALHA ao criar a pasta do projeto de exemplo. Detalhe:"
call :showout
exit /b 0
:pye_arquivo
call :say "  AVISO: ja existe um ARQUIVO (nao uma pasta) com esse nome. Nada foi alterado."
exit /b 0
:pye_dir_ok
if exist "%PYDIR%\ola.py" goto pye_ola_ok
>"%PYDIR%\ola.py" echo import sys
>>"%PYDIR%\ola.py" echo(
>>"%PYDIR%\ola.py" echo print("Ola, mundo! O Python esta funcionando.")
>>"%PYDIR%\ola.py" echo print("Versao:", sys.version.split()[0])
>>"%PYDIR%\ola.py" echo print("Interpretador:", sys.executable)
call :say "  Arquivo ola.py criado."
goto pye_set
:pye_ola_ok
call :say "  O arquivo ola.py ja existe (preservado)."
:pye_set
if not exist "%PYDIR%\.vscode\" mkdir "%PYDIR%\.vscode" >nul 2>&1
if exist "%PYDIR%\.vscode\settings.json" goto pye_set_ok
>"%PYDIR%\.vscode\settings.json" echo {
>>"%PYDIR%\.vscode\settings.json" echo     "python.defaultInterpreterPath": "${workspaceFolder}/.venv/Scripts/python.exe",
>>"%PYDIR%\.vscode\settings.json" echo     "python.terminal.activateEnvironment": true
>>"%PYDIR%\.vscode\settings.json" echo }
call :say "  Configuracao do VS Code criada (.vscode/settings.json): usa o ambiente .venv do projeto."
goto pye_venv
:pye_set_ok
call :say "  O arquivo .vscode/settings.json ja existe (preservado)."
:pye_venv
if exist "%PYDIR%\.venv\Scripts\python.exe" goto pye_venv_ja
call :say "  Criando o ambiente virtual: python -m venv .venv  (pode levar alguns segundos)"
%PY_CMD% -m venv "%PYDIR%\.venv" >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "python -m venv" %RC%
if exist "%PYDIR%\.venv\Scripts\python.exe" goto pye_venv_criado
call :say "  FALHA ao criar o ambiente virtual. Resposta do sistema:"
call :showout
exit /b 0
:pye_venv_criado
call :say "  Ambiente virtual criado."
goto pye_venv_teste
:pye_venv_ja
call :say "  O ambiente virtual .venv ja existe (preservado)."
:pye_venv_teste
"%PYDIR%\.venv\Scripts\python.exe" --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "python do .venv --version" %RC%
if "%RC%"=="0" goto pye_venv_ok
call :say "  AVISO: o python do .venv nao respondeu. Resposta do sistema:"
call :showout
exit /b 0
:pye_venv_ok
call :say "  Ambiente virtual testado e funcionando."
call :say "  Como usar: abra o VS Code, menu Arquivo, Abrir Pasta, e escolha a pasta do projeto."
call :say "  Abra o ola.py e aperte F5 para executar. Se o VS Code perguntar qual interpretador"
call :say "  usar, escolha o que tem .venv no nome. O terminal do VS Code ativa o .venv sozinho."
exit /b 0

rem ======================================================================
rem  [11/11] TESTES FINAIS E RELATORIO
rem ======================================================================
:final_report
call :say ""
call :say "[11/11] Testes finais e relatorio"
call :say "  Cada item abaixo foi testado agora, executando o comando real."
call :say ""

rem ---- 1. Git
call :check_git
if "%GIT_OK%"=="1" call :itemvar OK "1. Git instalado e respondendo: " GIT_VER
if not "%GIT_OK%"=="1" call :item FALHA "1. Git nao responde. Reinstale com: winget install --id Git.Git -e   (ou baixe em git-scm.com)"

rem ---- 2. GitHub CLI
call :check_gh
if "%GH_OK%"=="1" call :itemvar OK "2. GitHub CLI instalado e respondendo: " GH_VER
if not "%GH_OK%"=="1" call :item FALHA "2. GitHub CLI nao responde. Reinstale com: winget install --id GitHub.cli -e   (ou baixe em cli.github.com)"

rem ---- 3. Caminhos dos executaveis
if defined GIT_PATH call :itemvar OK "3a. git.exe localizado em: " GIT_PATH
if not defined GIT_PATH call :item FALHA "3a. Caminho do git nao identificado (git fora do PATH)."
if defined GH_PATH call :itemvar OK "3b. gh.exe localizado em: " GH_PATH
if not defined GH_PATH call :item FALHA "3b. Caminho do gh nao identificado (gh fora do PATH)."
if "%PTRC_git%"=="3" call :item AVISO "3c. O PATH permanente do usuario nao pode ser corrigido para o git. Reinicie o Windows e rode de novo."
if "%PTRC_gh%"=="3" call :item AVISO "3d. O PATH permanente do usuario nao pode ser corrigido para o gh. Reinicie o Windows e rode de novo."
if "%PATH_MUDOU%"=="1" call :item AVISO "3e. O PATH permanente foi corrigido: FECHE todos os terminais e abra de novo para valer neles."
if "%INSTALOU%"=="1" call :item AVISO "3f. Programas foram instalados agora: feche e abra os terminais abertos antes de usa-los."

rem ---- 4. Extensao gh-student
if "%GH_OK%"=="1" goto fr_ext_teste
call :item FALHA "4. Extensao gh-student nao testada porque o GitHub CLI nao funciona."
goto fr_ext_fim
:fr_ext_teste
call :ext_listed
if "%EXT_FOUND%"=="1" goto fr_ext_ok
call :item FALHA "4a. Extensao gh-student NAO esta instalada. Comando: gh extension install foundation50/gh-student"
goto fr_ext_fim
:fr_ext_ok
set "EXT_LINE="
findstr /i /c:"foundation50/gh-student" /c:"gh student" "%OUTF%" >"%TMPV%" 2>nul
for /f "usebackq delims=" %%L in ("%TMPV%") do if not defined EXT_LINE set "EXT_LINE=%%L"
call :itemvar OK "4a. Extensao instalada: " EXT_LINE
call :ext_help
if "%EXT_HELP_OK%"=="1" call :item OK "4b. gh student --help responde."
if not "%EXT_HELP_OK%"=="1" call :item FALHA "4b. gh student --help NAO responde. Reinstale: gh extension remove gh-student  e depois  gh extension install foundation50/gh-student"
if not "%EXT_HELP_OK%"=="1" goto fr_ext_fim
if "%EXT_ACCEPT%"=="1" call :item OK "4c. Subcomando accept identificado na ajuda da extensao."
if not "%EXT_ACCEPT%"=="1" call :item AVISO "4c. A ajuda nao menciona accept. Confira com gh student --help."
if "%EXT_SUBMIT%"=="1" call :item OK "4d. Subcomando submit identificado na ajuda da extensao."
if not "%EXT_SUBMIT%"=="1" call :item AVISO "4d. A ajuda nao menciona submit. Confira com gh student --help."
:fr_ext_fim

rem ---- 5. Autenticacao
if "%GH_OK%"=="1" goto fr_auth_teste
call :item FALHA "5. Autenticacao nao testada porque o GitHub CLI nao funciona."
goto fr_auth_fim
:fr_auth_teste
gh auth status -h github.com >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh auth status (teste final)" %RC%
if "%RC%"=="0" goto fr_auth_ok
call :item FALHA "5. Voce NAO esta autenticado no GitHub. Execute: gh auth login   (escolha GitHub.com e entre pelo navegador)"
goto fr_auth_fim
:fr_auth_ok
call :item OK "5a. Autenticacao ativa no github.com."
call :scopes_read
if "%SC_KNOWN%"=="0" goto fr_auth_fim
if "%SC_REPO%%SC_ORG%"=="11" call :item OK "5b. Permissoes repo e read:org presentes no login."
if not "%SC_REPO%%SC_ORG%"=="11" call :item AVISO "5b. Faltam permissoes no login. Execute: gh auth refresh -h github.com -s repo -s read:org"
:fr_auth_fim

rem ---- 6. Configuracoes do Git
if "%GIT_OK%"=="1" goto fr_cfg_teste
call :item FALHA "6. Configuracoes do Git nao testadas porque o Git nao funciona."
goto fr_cfg_fim
:fr_cfg_teste
call :cfg_get user.name GN
call :cfg_get user.email GE
call :cfg_get init.defaultBranch IB
call :cfg_get credential.helper CH
if defined GN call :item OK "6a. user.name definido."
if not defined GN call :item FALHA "6a. user.name AUSENTE. Use: git config --global user.name  seguido do seu nome entre aspas."
if defined GE call :itemvar OK "6b. user.email definido: " GE
if not defined GE call :item FALHA "6b. user.email AUSENTE. Use: git config --global user.email  seguido do seu e-mail entre aspas."
if defined IB call :itemvar OK "6c. init.defaultBranch definido: " IB
if not defined IB call :item AVISO "6c. init.defaultBranch ausente. Sugestao: git config --global init.defaultBranch main"
if defined CH call :itemvar OK "6d. credential.helper definido: " CH
if not defined CH call :item AVISO "6d. Nenhum credential.helper. Se pedir senha ao usar git, rode: gh auth setup-git"
:fr_cfg_fim

rem ---- 7. Pasta dos laboratorios
if exist "%LABDIR%\" goto fr_lab_teste
call :item FALHA "7. A pasta de laboratorios nao existe. Crie a pasta Laboratorios dentro da sua pasta de usuario."
goto fr_lab_fim
:fr_lab_teste
call :test_write
if "%LD_WRITE%"=="1" call :itemvar OK "7. Pasta de laboratorios existe e permite gravacao: " LABDIR
if not "%LD_WRITE%"=="1" call :item FALHA "7. A pasta de laboratorios existe, mas NAO permite gravacao. Verifique as permissoes."
:fr_lab_fim

rem ---- 8. Comandos do tutorial
if "%GH_OK%"=="1" goto fr_tut_teste
call :item FALHA "8. Comandos do tutorial nao testados porque o GitHub CLI nao funciona."
goto fr_tut_fim
:fr_tut_teste
set "TUT_OK=1"
gh auth login --help >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh auth login --help" %RC%
if not "%RC%"=="0" set "TUT_OK=0"
gh extension install --help >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "gh extension install --help" %RC%
if not "%RC%"=="0" set "TUT_OK=0"
if "%TUT_OK%"=="1" call :item OK "8. Comandos do tutorial disponiveis: gh auth login, gh extension install, gh student."
if not "%TUT_OK%"=="1" call :item FALHA "8. Algum comando do tutorial (gh auth login ou gh extension install) nao respondeu."
:fr_tut_fim

rem ---- 9. Python e pip
call :check_python
if "%PY_OK%"=="1" goto fr_py_ok
call :item FALHA "9a. Python nao responde. Instale com: winget install --id %PY_ID% -e   (ou baixe em python.org)"
goto fr_py_fim
:fr_py_ok
call :itemvar OK "9a. Python respondendo: " PY_VER
if "%PY_CMD%"=="py -3" call :item AVISO "9b. O comando python nao responde neste terminal, mas py -3 funciona. Feche e abra o terminal. Se continuar, desative o atalho python da Microsoft Store em Configuracoes, Aplicativos, Configuracoes avancadas, Aliases de execucao de aplicativo."
call :py_pip
if "%PIP_OK%"=="1" call :itemvar OK "9c. pip respondendo: " PIP_VER
if not "%PIP_OK%"=="1" call :item FALHA "9c. O pip nao responde. Tente no terminal: python -m ensurepip --upgrade"
if "%PTRC_python%"=="3" call :item AVISO "9d. O PATH permanente do usuario nao pode ser corrigido para o python. Reinicie o Windows e rode de novo."
:fr_py_fim

rem ---- 10. VS Code e extensoes
call :check_code
if "%CODE_OK%"=="1" goto fr_code_ok
call :item FALHA "10a. O comando code (VS Code) nao responde. Instale com: winget install --id Microsoft.VisualStudioCode -e   (ou baixe em code.visualstudio.com)"
goto fr_code_fim
:fr_code_ok
call :itemvar OK "10a. VS Code respondendo, versao: " CODE_VER
call :vsc_has ms-python.python
if "%VSC_HAS%"=="1" call :item OK "10b. Extensao Python (ms-python.python) instalada."
if not "%VSC_HAS%"=="1" call :item FALHA "10b. Extensao Python NAO instalada. Comando: code --install-extension ms-python.python"
call :vsc_has ms-python.vscode-pylance
if "%VSC_HAS%"=="1" call :item OK "10c. Extensao Pylance (ms-python.vscode-pylance) instalada."
if not "%VSC_HAS%"=="1" call :item AVISO "10c. Extensao Pylance nao instalada. Comando: code --install-extension ms-python.vscode-pylance"
:fr_code_fim

rem ---- 11. Ambiente Python (projeto de exemplo e PowerShell)
if "%PY_OK%"=="1" goto fr_pye_teste
call :item FALHA "11. Ambiente Python nao testado porque o Python nao funciona."
goto fr_pye_fim
:fr_pye_teste
if "%CRIAR_EXEMPLO%"=="0" goto fr_pye_pol
if exist "%PYDIR%\.venv\Scripts\python.exe" goto fr_pye_ok
call :item AVISO "11a. O ambiente virtual de exemplo nao existe. Para criar um em qualquer projeto: python -m venv .venv"
goto fr_pye_pol
:fr_pye_ok
"%PYDIR%\.venv\Scripts\python.exe" --version >"%OUTF%" 2>&1
set "RC=%errorlevel%"
call :logout "python do .venv --version (teste final)" %RC%
if "%RC%"=="0" call :itemvar OK "11a. Ambiente virtual de exemplo funcionando em: " PYDIR
if not "%RC%"=="0" call :item AVISO "11a. O .venv de exemplo existe, mas o python dele nao responde. Apague a pasta .venv do projeto de exemplo e rode este arquivo de novo."
:fr_pye_pol
if "%EP_RC%"=="0" call :item OK "11b. O PowerShell ja permite ativar ambientes virtuais."
if "%EP_RC%"=="1" call :item OK "11b. Politica do PowerShell ajustada para RemoteSigned (so para o seu usuario): o .venv pode ser ativado."
if "%EP_RC%"=="2" call :item AVISO "11b. A politica do PowerShell e controlada pela organizacao. Se o .venv nao ativar, use um terminal CMD no VS Code."
if "%EP_RC%"=="3" call :item AVISO "11b. Nao foi possivel ajustar a politica do PowerShell. Se o .venv nao ativar, use um terminal CMD no VS Code."
if "%EP_RC%"=="9" call :item AVISO "11b. Nao foi possivel verificar a politica do PowerShell. Se o .venv nao ativar, use um terminal CMD no VS Code."
:fr_pye_fim

call :say ""
call :say "------------------------------------------------------------"
call :say "  RESUMO:  OK = %OKS%    AVISO = %AVISOS%    FALHA = %FALHAS%"
call :say "------------------------------------------------------------"
if not "%FALHAS%"=="0" goto fr_com_falha
set "EXIT_CODE=0"
if "%AVISOS%"=="0" call :say "  Tudo certo: o ambiente esta pronto."
if not "%AVISOS%"=="0" call :say "  O ambiente esta utilizavel, mas leia os itens AVISO acima."
goto fr_proximos
:fr_com_falha
call :say "  Ha itens com FALHA. Leia a acao indicada em cada um, corrija e execute este arquivo de novo."
call :say "  Se o problema persistir, envie o arquivo de log ao professor (ele nao guarda senhas nem tokens)."
:fr_proximos
if "%PATH_MUDOU%%INSTALOU%"=="00" goto fr_log
call :say ""
call :say "  IMPORTANTE: feche TODAS as janelas de terminal (CMD, PowerShell, VS Code) e abra de novo."
:fr_log
call :say ""
call :say "  Este programa NAO aceitou nem enviou nenhum laboratorio."
call :say "  Para cada atividade, siga o tutorial: gh student accept (com organizacao, turma e atividade) e depois gh student submit."
call :sayvar "  Log desta execucao: " LOG
call :sayvar "  Backups (se houve alteracao): " ADS_BKPDIR
exit /b 0

rem ======================================================================
rem  FIM: limpa somente os arquivos temporarios criados por este programa
rem ======================================================================
:fim
if defined OUTF del "%OUTF%" >nul 2>&1
if defined ADS_OUT del "%ADS_OUT%" >nul 2>&1
if defined ADS_PS1 del "%ADS_PS1%" >nul 2>&1
if defined TMPV del "%TMPV%" >nul 2>&1
if defined TMPS del "%TMPS%" >nul 2>&1
if defined MARK del "%MARK%" >nul 2>&1
echo.
pause
exit /b %EXIT_CODE%

rem ======================================================================
rem  Fim do codigo em lote. Abaixo fica o auxiliar PowerShell (nunca
rem  executado pelo CMD; o programa o extrai no inicio).
rem ======================================================================
#PSBEGIN
$ErrorActionPreference = 'Stop'
$act = $env:ADS_ACTION

function Say([string]$m) {
  Write-Host $m
  try { [IO.File]::AppendAllText($env:ADS_LOG, $m + [Environment]::NewLine) } catch { }
}

function Split-Entries([string]$s) {
  if (-not $s) { return @() }
  return @($s.Split(';') | Where-Object { $_ -and $_.Trim() })
}

function Norm([string]$p) {
  if (-not $p) { return '' }
  $e = [Environment]::ExpandEnvironmentVariables($p.Trim().Trim('"'))
  return $e.TrimEnd('\').ToLowerInvariant()
}

function Has-Dir($entries, [string]$dir) {
  $n = Norm $dir
  foreach ($e in $entries) { if ((Norm $e) -eq $n) { return $true } }
  return $false
}

function Get-RegPath([string]$scope) {
  try {
    if ($scope -eq 'User') {
      $k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment')
    } else {
      $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SYSTEM\CurrentControlSet\Control\Session Manager\Environment')
    }
    if (-not $k) { return '' }
    $v = $k.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
    $k.Close()
    return [string]$v
  } catch { return '' }
}

try {
  switch ($act) {

    'ping' { $global:ADS_RC = 0 }

    'procpath' {
      # PATH desta janela + entradas do sistema/usuario que ainda nao estao nele (nada e removido)
      $cur = [string]$env:Path
      $seen = @{}
      foreach ($e in (Split-Entries $cur)) { $seen[(Norm $e)] = $true }
      $add = @()
      foreach ($sc in @('Machine', 'User')) {
        foreach ($e in (Split-Entries (Get-RegPath $sc))) {
          $n = Norm $e
          if ($n -and -not $seen.ContainsKey($n)) {
            $seen[$n] = $true
            $add += [Environment]::ExpandEnvironmentVariables($e.Trim().Trim('"'))
          }
        }
      }
      if ($add.Count -gt 0) {
        $new = $cur.TrimEnd(';') + ';' + ($add -join ';')
        if ($new.Length -lt 7500) { [IO.File]::WriteAllText($env:ADS_OUT, $new) }
      }
      $global:ADS_RC = 0
    }

    'pathfix' {
      $tool = $env:ADS_TOOL
      $cands = @()
      if ($tool -eq 'git') {
        $exe = 'git.exe'; $nome = 'Git'
        foreach ($rk in @('HKLM:\SOFTWARE\GitForWindows', 'HKCU:\SOFTWARE\GitForWindows')) {
          try {
            $ip = (Get-ItemProperty -LiteralPath $rk -ErrorAction Stop).InstallPath
            if ($ip) { $cands += (Join-Path $ip 'cmd') }
          } catch { }
        }
        $cands += @("$env:ProgramFiles\Git\cmd", "${env:ProgramFiles(x86)}\Git\cmd", "$env:LOCALAPPDATA\Programs\Git\cmd")
      } elseif ($tool -eq 'python') {
        $exe = 'python.exe'; $nome = 'Python'
        foreach ($r in @("$env:LOCALAPPDATA\Programs\Python", $env:ProgramFiles)) {
          if ($r -and (Test-Path -LiteralPath $r)) {
            Get-ChildItem -LiteralPath $r -Directory -Filter 'Python3*' -ErrorAction SilentlyContinue |
              Sort-Object { [int](($_.Name -replace '\D', '0')) } -Descending |
              ForEach-Object { $cands += $_.FullName }
          }
        }
      } else {
        $exe = 'gh.exe'; $nome = 'GitHub CLI'
        $cands += @("$env:ProgramFiles\GitHub CLI", "${env:ProgramFiles(x86)}\GitHub CLI", "$env:LOCALAPPDATA\Programs\GitHub CLI")
      }

      $found = $null
      foreach ($d in $cands) {
        if ($d -and (Test-Path -LiteralPath (Join-Path $d $exe))) { $found = $d; break }
      }
      if (-not $found) {
        Say ("  [$nome] executavel nao encontrado nas pastas padrao de instalacao.")
        $global:ADS_RC = 2
        return
      }

      $sys = Split-Entries (Get-RegPath 'Machine')
      $usr = Split-Entries (Get-RegPath 'User')
      $iS = Has-Dir $sys $found
      $iU = Has-Dir $usr $found
      Say ("  [$nome] executavel encontrado em: $found")
      Say ("    PATH do sistema contem a pasta:  " + $(if ($iS) { 'SIM' } else { 'NAO' }))
      Say ("    PATH do usuario contem a pasta:  " + $(if ($iU) { 'SIM' } else { 'NAO' }))
      [IO.File]::WriteAllText($env:ADS_OUT, $found)

      if ($iS -or $iU) {
        Say '    PATH persistente ja inclui a pasta. Nada a corrigir.'
        $global:ADS_RC = 0
        return
      }

      # a pasta nao esta em nenhum PATH persistente: so corrige se o comando hoje depende dela
      $wd = ''
      if ($env:ADS_WHERE) { try { $wd = Split-Path -LiteralPath $env:ADS_WHERE -Parent } catch { $wd = '' } }
      if ($wd -and ((Norm $wd) -ne (Norm $found))) {
        Say '    O comando funciona a partir de outra pasta. Nenhuma correcao necessaria.'
        $global:ADS_RC = 0
        return
      }

      $old = Get-RegPath 'User'
      if ($old) { $new = $old.TrimEnd(';') + ';' + $found } else { $new = $found }
      if ($new.Length -gt 7000) {
        Say '    O PATH do usuario ja e muito longo; ele NAO sera alterado automaticamente.'
        $global:ADS_RC = 3
        return
      }

      $bk = Join-Path $env:ADS_BKPDIR ('path_usuario_' + $env:ADS_STAMP + '.txt')
      try {
        if (-not (Test-Path -LiteralPath $bk)) { [IO.File]::WriteAllText($bk, [string]$old) }
      } catch {
        Say '    Nao foi possivel salvar o backup do PATH. Nada foi alterado.'
        $global:ADS_RC = 3
        return
      }

      $k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
      $k.SetValue('Path', $new, [Microsoft.Win32.RegistryValueKind]::ExpandString)
      $k.Close()

      if (Has-Dir (Split-Entries (Get-RegPath 'User')) $found) {
        Say '    PATH do USUARIO corrigido: a pasta foi ACRESCENTADA ao final (nada foi removido).'
        Say ("    Backup do PATH anterior: $bk")
        try {
          [Environment]::SetEnvironmentVariable('ADS_REFRESH_TMP', '1', 'User')
          [Environment]::SetEnvironmentVariable('ADS_REFRESH_TMP', $null, 'User')
        } catch { }
        $global:ADS_RC = 1
      } else {
        Say '    A gravacao do PATH nao pode ser confirmada.'
        $global:ADS_RC = 3
      }
    }

    'execpol' {
      # Politica de execucao do PowerShell: so mexe no escopo do USUARIO e so se hoje bloquearia o Activate.ps1
      $mp = [string](Get-ExecutionPolicy -Scope MachinePolicy)
      $up = [string](Get-ExecutionPolicy -Scope UserPolicy)
      $cu = [string](Get-ExecutionPolicy -Scope CurrentUser)
      $lm = [string](Get-ExecutionPolicy -Scope LocalMachine)
      Say ("  Politica de execucao do PowerShell: usuario=$cu  maquina=$lm  organizacao=$mp/$up")
      if (($mp -ne 'Undefined') -or ($up -ne 'Undefined')) {
        Say '    A politica e definida pela organizacao. Nada sera alterado.'
        $global:ADS_RC = 2
        return
      }
      if ($cu -ne 'Undefined') { $eff = $cu } elseif ($lm -ne 'Undefined') { $eff = $lm } else { $eff = 'Restricted' }
      if (($eff -ne 'Restricted') -and ($eff -ne 'AllSigned')) {
        Say ("    A politica em vigor ($eff) ja permite scripts locais. Nada a alterar.")
        $global:ADS_RC = 0
        return
      }
      Say ("    A politica em vigor ($eff) bloquearia a ativacao do .venv no PowerShell.")
      try { Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force -ErrorAction Stop } catch { }
      $cu2 = [string](Get-ExecutionPolicy -Scope CurrentUser)
      if ($cu2 -eq 'RemoteSigned') {
        Say ("    Politica do USUARIO alterada de $cu para RemoteSigned (nada mais foi alterado no computador).")
        $global:ADS_RC = 1
      } else {
        Say '    Nao foi possivel gravar a politica do usuario.'
        $global:ADS_RC = 3
      }
    }

    default { $global:ADS_RC = 9 }
  }
} catch {
  Say ('  Erro interno no auxiliar PowerShell: ' + $_.Exception.Message)
  $global:ADS_RC = 9
}
#PSEND
