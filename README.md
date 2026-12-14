<p align="center"><img src="bin/assets/logo.png" alt="Kauê Modz" width="460"></p>

# Kauê Modz

> [!IMPORTANT]
> **Para jogar, baixe o `Kaue-Modz-vX.Y.zip` em [Releases](https://github.com/kaueyago/Kaue-Modz/releases/latest)**, na parte *Assets*.
> O botão verde **Code → Download ZIP** e o *Source code* trazem só o código-fonte, **sem o `vodka.exe`, o `larp.exe` e as DLLs**, e o jogo não abre.

**Kauê Modz reúne as melhores features do Larp e do VODKA em uma coisa só, otimizada e toda em português, com a geração de quadros liberada em até 6x nas placas RTX 2000 e 3000.**

Build feita por **Kauê Modz** — YouTube: <https://www.youtube.com/@eukaueyago> · X: <https://x.com/eukaueyago>

Feito para RTX séries 2000/3000/4000/5000, com suporte experimental a placas AMD. Traz um launcher próprio, em preto e vermelho, v1.1 beta (a v1.0 continua a estável): layout AmericasLauncher adaptado e autêntico Kauê Modz em preto/vermelho, hero Jogar rápido com arte GTA 6, nova logo KM na sidebar, aba Mods estilo VODKA com toggles, pasta extra e console, onde você escolhe o gerador de quadros, o multiplicador e o console, e ajusta todas as opções gráficas antes de jogar.

> [!WARNING]
> **O suporte a placas AMD é experimental.** O launcher detecta a placa sozinho: NVIDIA abre o núcleo VODKA, AMD abre o núcleo do Larp (larp-amd 4.7.3). Ainda não testamos numa AMD de verdade, e há relatos de crashes em algumas placas. Placas Intel não são suportadas. Placas GTX não têm suporte oficial: o launcher avisa e deixa marcado o FSR 3 FG em 2x para quem quiser tentar.

> **Não inclui arquivos do jogo.** Você precisa da sua própria pasta do jogo (a que tem `game_scarlett_master.exe`).

## Como jogar

1. Extraia o `Kaue-Modz-vX.Y.zip` em qualquer pasta.
2. Abra **`Kauê Modz Launcher.exe`**. Na primeira vez ele pede a pasta do jogo.
3. Escolha o gerador de quadros, o multiplicador e Series S ou X, e clique em **JOGAR**.
4. Na primeira abertura o jogo compila os shaders ("Compilando pipelines"). Essa vez demora e engasga mais; depois fica normal.

No **Início** do launcher, **Esquema de controles** troca os ícones que aparecem dentro do jogo entre **PC** (padrão, teclas do teclado/mouse), **PlayStation** e **Xbox**, com o mesmo mapeamento do VODKA. Vale na próxima vez que jogar.

Dentro do jogo: **F10** abre as configurações (em português) e **F9** mostra FPS e memória.

O F10 tem o visual novo do Larp: **Q / E** trocam de aba, **Enter** escolhe, **Espaço** volta a opção ao padrão, **F** volta a aba inteira, **Esc** volta, e as setas mudam a opção na hora. No controle: LB/RB, A, X, Y e B, e com o controle ligado o jogo mostra os botões dele e esconde o cursor do mouse. A tecla **M** troca para o menu clássico, que tem também a página de Controles (trocar teclas).

### Atualização automática

Quando sair uma versão nova, o launcher mostra um aviso no menu lateral. **Clique no aviso**: o launcher baixa o pacote de atualização da Release mais nova, instala sozinho por cima da sua pasta (saves, configurações e a pasta do jogo escolhida são mantidos) e abre de novo. Não precisa baixar nem mover pasta na mão.

Se o jogo estiver aberto, o launcher avisa que é preciso fechar o jogo para atualizar.

Também dá para atualizar na mão, se preferir: baixe o **`Kaue-Modz-update-vX.Y.zip`** em [Releases](https://github.com/kaueyago/Kaue-Modz/releases/latest), feche o jogo e o launcher, e copie o conteúdo dele para dentro da sua pasta, substituindo os arquivos.

### Saves

Na aba **Jogar** do launcher, o bloco **SAVES** mostra seus jogos salvos, abre a pasta do savegame e importa o save de outra pasta do Kauê Modz, StivenLVDK, StivenLarp, Larp ou VODKA. O save atual vira backup em `data\7952987A\saves-backup` antes da troca.

### Se algo der errado

O jogo grava logs na pasta `logs\` a cada abertura. Mande essa pasta para quem for te ajudar.

O Windows pode avisar na primeira vez, porque o `.exe` não tem assinatura digital. Clique em *Mais informações* e depois em *Executar assim mesmo*.

Dúvidas e ajuda: siga-nos no X — <https://x.com/eukaueyago>

## Geradores de quadros

| Opção | Placas | Multiplicador |
|---|---|---|
| **MFG Super Motion** (recomendado): DLSS Frame Generation liberado pelo dlssg_sm86 | NVIDIA RTX 20 e 30 | 2x a 6x (4x recomendado) |
| &nbsp;&nbsp;Estilo *Fluidez alta, imagem mais limpa* (recomendado) | Preset A (modelo completo) | |
| &nbsp;&nbsp;Estilo *Fluidez Máxima* | Preset C (FG Lite), movimento mais liso | |
| **DLSS FG nativo**: o Frame Generation da própria placa, sem mods. A melhor opção para quem tem RTX 40/50 | RTX 40 e 50 (padrão nas RTX 50) | RTX 50 até 6x com driver 595.97 ou mais novo, RTX 40 2x |
| **FSR 3 FG** | NVIDIA RTX 20 a 50 e AMD (experimental) | 2x |
| **XeSS FG** (recomendado nas AMD): o gerador da Intel | AMD (experimental) | 2x |
| **MVFG**: o gerador do Larp | AMD (experimental) | 2x a 6x |

O launcher detecta a placa, abre o núcleo certo (VODKA em NVIDIA, Larp em AMD) e mostra só o que ela suporta. No alto de *Geração de quadros*, a chave **Ligada / Desligada** desliga qualquer gerador sem precisar entrar no jogo.

No launcher, a aba **Correções realizadas** lista tudo o que foi corrigido na build, incluindo erros do VODKA e do Larp, e a aba **Orientações** reúne as dicas para o jogo rodar liso.

## Gráficos Avançados

No launcher, a aba **Gráficos Avançados** traz as mesmas opções gráficas do F10 (resolução, upscaler, sombras, texturas, água…), separadas em abas por categoria. Cada mudança é salva na hora no `data\7952987A\settings.ini`, que é o mesmo arquivo que o jogo e o F10 usam. A resolução (720p, 936p, 1080p, 2K ou 4K) também muda dentro do jogo, no F10, e vale na próxima vez que você abrir.

## Requisitos

- Windows 10 (2004 ou mais novo) ou Windows 11, e um processador com AVX2.
- Para o MFG Super Motion: NVIDIA RTX 20 ou 30, driver recente e **Agendamento de GPU acelerado por hardware ligado** (Configurações > Sistema > Vídeo > Gráficos, depois reinicie o PC). O launcher avisa se estiver desligado.
- **Arquivo de paginação do Windows no Disco Local C:**, de preferência num SSD NVMe junto com o jogo. O launcher mostra como trocar na primeira abertura e na aba **Orientações**.
- 16 GB de RAM funcionam, mas ficam no limite: feche navegador e Discord antes de jogar.
- Dica: no Painel de Controle da NVIDIA, aumente o *Tamanho do cache do sombreador* para 10 GB ou Ilimitado.

## O que tem aqui

- Launcher gráfico (`bin/launcher.ps1`), aberto por `Kauê Modz Launcher.exe` (fonte em `bin/assets/launcher-exe.cs`), em preto e vermelho, v1.1 beta (a v1.0 continua a estável): layout AmericasLauncher adaptado e autêntico Kauê Modz em preto/vermelho, hero Jogar rápido com arte GTA 6, nova logo KM na sidebar, aba Mods estilo VODKA com toggles, pasta extra e console, com atualização automática pelo aviso de nova versão (`bin/updater.ps1`).
- `bin/placa.ps1`: descobre se a placa é NVIDIA ou AMD pelo código do fabricante.
- `bin/launch.ps1`: abre o `vodka.exe` (NVIDIA) ou o `larp-amd/larp.exe` (AMD) com o gerador escolhido e o tema vermelho do menu.
- `bin/vodka.exe` (na Release): o [VODKA v0.7.3](https://github.com/skuza-oss/vodka) oficial (tudo do 0.6.3 pra frente: saves em segundo plano, FOV de primeira pessoa, Mods/VISE, partículas, shaders, streaming, binding direto de shaders e hotfix de blocos escuros RTX 40 corrigidos; sidecars .cbvs/.srvs/.tsrvs/.tuavs completos), F10 em português.
- `bin/larp-amd/larp.exe` (na Release): o [larp-amd 4.7.3](https://github.com/iceboerg00/larp-amd), de iceboerg00, recompilado com o MVFG, o visual e os ajustes do StivenLVDK (`bin/larp-amd/stivenlvdk-larp.patch`). Não é uma build oficial do larp-amd nem do LarpCity.
- Configurações otimizadas em `data/7952987A/settings.ini`, e "Restaurar padrão" no launcher para voltar a elas.

## Créditos

Build feita por **Kauê Modz**: <https://www.youtube.com/@eukaueyago> · <https://x.com/eukaueyago>

- **StivenLVDK**, de **Stiven Melo**, código aberto (GPL-3.0), a base desta build: <https://github.com/Stiven0101/StivenLVDK>
- **VODKA**, de skuza, código aberto (GPL-3.0): <https://github.com/skuza-oss/vodka>
- **Larp (LarpCity)**, o projeto que deu origem a tudo, código aberto (GPL-3.0-or-later): <https://github.com/larpcity/larp>
- **larp-amd**, de iceboerg00, a base do núcleo para AMD, código aberto (GPL-3.0-or-later): <https://github.com/iceboerg00/larp-amd>
- **MFG Super Motion / dlssg_sm86**, de sdli1995, licença MIT (`bin/sm86/licencas/`).
- **VI-Ultrawide**, de outcome, incluído no VODKA.
- **NVIDIA Streamline e DLSS**, da NVIDIA. **AMD FidelityFX (FSR)**, da AMD. **Intel XeSS Frame Generation**, da Intel (licença em `bin/larp-amd/xess/`).

## Licença

GPL-3.0, a mesma do StivenLVDK, do VODKA e do Larp (veja `LICENSE`). Os componentes de terceiros seguem as próprias licenças.

Projeto de fã, sem nenhuma ligação com a Rockstar Games ou a Take-Two Interactive.


## v1.0 final

Versão final consolidada, com tudo junto:

- **1 só .exe**: `Kaue-Modz-Launcher.exe` instala em `%LOCALAPPDATA%\KaueModz\app`; mods em `%LOCALAPPDATA%\KaueModz\mods`, abertos pelo launcher. Botão **Instalar Kauê Modz Menu** na aba Mods.
- **Layout AmericasLauncher adaptado**, autêntico Kauê Modz em preto/vermelho: barra de título, sidebar com categorias e nova logo KM, hero **Jogar rápido** com arte GTA 6 personalizada, aba Mods igual aos prints do VODKA, sem tirar nenhuma funcionalidade.
- **Núcleo VODKA v0.7.1** (tudo do 0.6.3 pra frente), F10 em pt-BR; aba **Correções** lista as correções do port versão a versão.
- **Atualização automática com barra de progresso** pelo aviso no launcher, sem travar a janela.
- **Saves**: importar buscando no PC, Abrir pasta manual e presets de save (dropdown no visual do launcher) instalando no lugar certo, com backup.
- Créditos mantidos: StivenLVDK/Stiven Melo, VODKA/skuza, Larp/LarpCity, larp-amd, AmericasLauncher (layout), dlssg_sm86 e demais componentes nas licenças próprias.

## v1.1 beta (prerelease — a v1.0 continua sendo a estável)

> [!WARNING]
> **Beta de verdade:** núcleo novo (VODKA 0.7.3), primeira abertura recompila os shaders **uma vez** (10–30 min, mais em PC fraco; não feche no meio e não apague a pasta `cache`). AMD continua **experimental e não testado numa AMD real**; Intel não é suportada. Quem está bem na v1.0 pode esperar a versão estável — a beta **não** entra pelo aviso automático de atualização, é download manual na página de Releases.

O que mudou:

- **Saves corrigidos (causa-raiz):** instalar preset/importar agora **substitui** a pasta de saves inteira (antes copiava por cima e o jogo continuava lendo a versão antiga do save, ou caía no prólogo). Backup do save atual renomeado em `data\7952987A\saves-backup\<data-hora>`, destino vazio, verificação de containers/versão/hash e restauração automática se falhar. O diálogo mostra o caminho completo do destino.
- **Núcleo NVIDIA VODKA 0.7.3 oficial** (pacote completo, hash conferido contra o `SHA256SUMS.txt` do projeto, incluindo os sidecars `.cbvs/.srvs/.tsrvs/.tuavs` que o updater antigo pulava). **Impacto no cache:** recompila uma vez na primeira abertura. DLSS 5 Neural do VODKA fica **desligado/não incluído** nesta beta.
- **Núcleo AMD:** continua larp-amd 4.7.3 recompilado (é a versão mais nova do projeto; não é binário oficial e não foi testado em AMD real).
- **Presets gráficos nomeados** na aba Jogar: **Fraco / Equilibrado / Forte / Ultra**, só com opções confirmadas, com sugestão pela sua VRAM/RAM detectadas. Gerador de quadros ligado agora garante upscaler explícito (DLSS/FSR).
- **Gráficos Avançados:** nomes das chaves atualizados para os do núcleo atual (antes ~20 opções gravavam chave antiga que o jogo ignorava), XeSS removido como upscaler (é só gerador, no AMD), limite de FPS sincronizado com o `options.ini`.
- **Atualização/restaurar:** updater preserva `settings.ini`, `options.ini`, `launcher.json`, preset sm86, saves, mods e os caches `cache` **e** `cache-amd`, com backup da configuração antes; integridade do `shader-replace` conferida por manifesto de hashes. Restaurar padrão não falha mais no meio.
- **Avisos:** primeira abertura da beta explica a recompilação; se o jogo fechar com erro, o launcher explica a causa provável em português na próxima abertura e aponta a pasta `logs` (logs anteriores rotacionados, últimos 5).

Problemas conhecidos / não testado:

- AMD real, Intel, GTX, notebook híbrido e PC com 16 GB de RAM: **não testados** nesta beta.
- Colapso de FPS após 15–90 min em placa de 8 GB, áudio estalando após ~1h e artefatos visuais por placa são problemas conhecidos da cena (upstream), mitigados mas não eliminados.
- FPS gerado (Frame Generation) não é FPS real; o F9 mostra os dois.
- O título do menu F10 dentro do núcleo continua sendo o do binário upstream.
- Só baixe de `github.com/kaueyago/Kaue-Modz`. Nunca rode comando colado de comentário/vídeo; o `.exe` não tem assinatura digital (aviso do SmartScreen é esperado).

Créditos: Kauê Modz (build), StivenLVDK/Stiven Melo (base, GPL-3.0), VODKA/skuza (GPL-3.0), Larp/LarpCity e larp-amd/iceboerg00 (GPL-3.0-or-later), AmericasLauncher/isaac-btw (layout e presets de save, GPL-3.0), dlssg_sm86/sdli1995 (MIT), VI-Ultrawide/outcome, NVIDIA Streamline/DLSS, AMD FSR e Intel XeSS nas licenças próprias.


> Abertura do jogo (v1.1 beta): `lazy_pipelines = on` é o padrão em `options.ini` — pula o replay completo de pipelines (fila medida no PC de teste: 3.609 x 99.773). Com `off` volta o comportamento antigo: abertura bem mais longa, menos engasgo ao entrar em área nova.
