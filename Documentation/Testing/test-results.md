# Resultados da preparação local

## A espada vira ponte • 0.4.4 (12)
ci/ponte.gd usa eventos de toque simulados, corre pela lâmina, agarra, atravessa a mão e o braço, ataca e verifica o retorno à campanha. ci/ponte_queda.gd cobre estocada, salto, soltura, fôlego esgotado, perda da janela e reinício. O teste visual em software cobre janelas de 960 × 540 e 900 × 406. O vídeo usa 30 FPS fixos e não mede a velocidade real do aparelho.

Pendente no POCO F6. Repetir três vezes em cada limite de FPS, conferir o diagnóstico, toque na argola, reconhecimento do fecho, sobreposição da interface, estabilidade térmica e fluidez. Conferir se o jogador entende a transferência mantendo o direcional pressionado sem precisar de instruções externas.

## Rei da Coroa • prévia Android, compilação 11 de Ecos Rei 0.4.4
Godot 4.7.2 no Linux. O teste ci/coroa.gd parte do portão, com os guardas vencidos e selo ativo. Usa entradas de movimento, pulo e ataque até a vitória. Faz uma segunda tentativa na primeira abertura para verificar o limite de dano. O teste ci/coroa_erros.gd mede a perda da abertura, danos dos padrões isolados e reinício. O teste de capítulo usa reposicionamento e verifica progressão. A sessão pelo menu de treino a 60 FPS simulados venceu e retornou à campanha com as mesmas marcas.

A captura usa entradas programadas e renderização por software a 30 FPS fixos. Depois da gravação foi ajustado o preenchimento da linha de aviso da espada. No POCO F6, verificar a leitura da faixa azul, precisão do salto com ataque e acessibilidade do degrau superior. Comparar efeitos completos e reduzidos com diagnóstico ativo. Não houve teste físico.

## Rei da Espada 0.4.4
Godot 4.7.2, Linux. Cenas dirigidas em 16:9 e 20:9, renderização por software. Verificados preparo, contato, saída do herói pela esquerda e leitura da espada no portão. ci/rei.gd testa as pedras e o confronto com inimigos já vencidos e selo ativo. A variante a 60 FPS duplica os quadros de cada comando. Falta conferir fluidez, transparência do portão e controles no POCO F6. Para rever a luta use uma campanha com o Refúgio ainda em aberto.

Escopo inicial em main sem commit. Versões no [inventário](../Development/environment.md).

| Verificação | Resultado | Evidência |
| --- | --- | --- |
| Git na raiz original | BLOQUEADO | git status informou ausência de repositório |
| Executável | APROVADO | godot --version e godot4 --headless --version retornaram 4.7.2.stable.official.ed1daf0bf |
| Interface de validação | VALIDAÇÃO ESTÁTICA | Ajuda lista --check-only com --script |
| Estrutura e YAML | APROVADO | Manifesto de 16 Markdown, quatro cabeçalhos carregados com PyYAML, nomes e descrições conferidos |
| Instruções | VALIDAÇÃO ESTÁTICA | Escopos, sequência, referências e categorias de QA revisados |
| Git local | APROVADO | Revisão dos arquivos novos e checagem de espaços pelo Git |
| Jogo, scripts, importação, CI e exportações | NÃO EXECUTADO | Nenhum projeto criado ou fornecido localmente |
| Medições Android | BLOQUEADO | Sem aparelho real disponível |

Em próximas entradas informe revisão, comandos, critério, observações, status e link para defeitos ou logs sanitizados.

## Consolidação para GitHub

- APROVADO — os 16 arquivos recuperados coincidiram byte a byte com o ZIP original antes da atualização dos registros.
- VALIDAÇÃO ESTÁTICA — a API do GitHub para wagnerromenass-cloud/Codex indicou lista de branches vazia e resposta 409 Git Repository is empty. Não havia workflows, instruções ou projeto anteriores no destino.
- APROVADO — consulta headless de versão repetida com cache temporário. A versão permaneceu 4.7.2.stable.official.ed1daf0bf.
- NÃO EXECUTADO — descoberta automática das Skills em uma sessão futura. A leitura direta está prevista no AGENTS.md.

## Ecos dos Colossos · Fase 1 sobre c948479

- APROVADO — consulta de versão com cache temporário e godot4 --headless --version retornou 4.7.2.stable.official.ed1daf0bf.
- APROVADO — leitura direta de AGENTS.md e quatro Skills. PyYAML validou nome e descrição de cada especialização.
- APROVADO — D1 documental. Conferidos os 17 caminhos previstos, links relativos, estrutura das tabelas, IDs de recursos, fases e escopo do diff com git diff --cached --check.
- VALIDAÇÃO ESTÁTICA — revisão do ciclo do MVP, contratos, riscos e critérios. Orientação anterior de Mobile ajustada para começar por Compatibility.
- NÃO EXECUTADO — I1, V1, B1, C1, G1, S1, P1, X1, importação, CI e exportações. Não há jogo nesta fase.
- BLOQUEADO — medições em Android real sem aparelho disponível. Nenhum valor de desempenho observado.

## Item 19 · referência visual

- VALIDAÇÃO ESTÁTICA — prancha REF01 inspecionada na conversa. Alinhados GDD, bíblia, prompts e manifesto com 18 grupos após inclusão de W04. O retrato substitui a orientação anterior de elmo.
- BLOQUEADO na revisão inicial — o arquivo ainda não estava disponível. Resolvido no fechamento abaixo.
- NÃO EXECUTADO — capturas V1, medições P1, produção de recursos e integração. Indicadores da prancha são ilustrativos.

## Fechamento da Fase 1 · REF01

- APROVADO — ZIP verificado com unzip -t. Comparação byte a byte da entrada com a cópia via cmp e conferência de [SHA-256](../Development/art/reference/REF01.sha256). Decodificação integral em memória confirmou WebP de 1536 × 1024. Extensão .png mantida conforme recebida.
- APROVADO — D1, links e tabelas da documentação, quatro cabeçalhos YAML, 18 grupos gráficos, 12 itens de backlog, dez fases e revisão de espaços no diff Git.
- VALIDAÇÃO ESTÁTICA — a matriz conceitual orienta V1. O reparo W03 e os elementos W04 têm instruções próprias, separadas dos planos contínuos.
- NÃO EXECUTADO — jogo, capturas reais, desempenho e exportações permanecem fora da Fase 1.

## Fase 2 · APK técnico 0.2.0

- APROVADO — SHA-256 de REF01, integração fast-forward de 2991446, editor 4.7.2 oficial, verificação SHA-512 dos templates e importação limpa após correções.
- APROVADO — ci/check.sh verificou sete scripts com --check-only, inicialização por 60 quadros e game/tests/smoke.gd. Foram 32 verificações por execução, zero falhas tanto a 30 como a 60 quadros simulados por segundo. Isso não mede FPS do aparelho.
- I1 automatizado — correspondência de teclas, piso, aceleração, caminhada, corrida, frenagem, salto, gravidade, direção aérea, buffer, tolerância de borda, plataforma unidirecional, obstáculo, dois retornos após queda, toque sintético simultâneo, soltura independente, foco, pausa, diagnóstico, limite de FPS, antecipação e limites da câmera. Verificados viewports lógicos 1280×720, 1600×720 e 1280×960.
- CORREÇÕES — removida chamada de entrada indisponível, protegido SpriteFrames vazio, corrigidos recuo e tipo no desenho do piso. A janela headless de 64×64 exigiu definir resolução antes de injetar toques. Ativados ETC2/ASTC, ícone provisório e Build Tools 36 para exportação.
- APROVADO — ci/android.sh produziu localmente Ecos.apk de 28305113 bytes, SHA-256 618af7eb58ae8d37e7226065bd49505bcb22a9a8fc6bb7818adaff5b3c39ea26. apksigner confirmou v2 e v3. aapt confirmou apenas arm64-v8a, API mínima 24, alvo 36 e orientação horizontal.
- VALIDAÇÃO ESTÁTICA — captura do jogo em execução gráfica Linux, Compatibility, 1280×720 com HUD móvel ativado. Arcos, capa vermelha e posições dos controles seguem a composição de REF01. Materiais e anatomia são provisórios.
- NÃO EXECUTADO — instalação em dispositivo, teste de toque físico, medição térmica, consumo e desempenho real. Não declarar M01 aceito no POCO F6 antes dessa etapa.
- CI — execução 49717997369 falhou por sdkmanager ausente do PATH e 49718139005 por diretório pai ausente. Após baixar pacotes oficiais com hashes e criar diretórios, a [execução 49718249583](https://github.com/wagnerromenass-cloud/Codex/actions/runs/49718249583) passou no commit e743d7f. [APK de CI e checksum próprio](https://github.com/wagnerromenass-cloud/Codex/actions/runs/49718249583/artifacts/16962749735) e [logs](https://github.com/wagnerromenass-cloud/Codex/actions/runs/49718249583/artifacts/16962864231). A assinatura efêmera da CI pode diferir da local.

## Combate · Etapa 1 — golpes com peso (0.4.2)

- APROVADO — ci/check.sh com Godot 4.7.2.stable.official.ed1daf0bf em nuvem Linux: importação, --check-only de todos os scripts, inicialização, smoke 44/0, duelo 33/0 e capítulo 266/0, a 30 e 60 quadros simulados.
- NOVOS CASOS — pausa de impacto por golpe (leve 0,05 s, pesado 0,12 s, final 0,20 s), tremor proporcional, empurrão imediato + deslize, resistência da Sentinela (metade), câmera lenta do golpe final que começa e termina, pool fixo de respingos e opção "Efeitos" reduzida sem tremor, sangue nem câmera lenta.
- AJUSTES DE TESTE — "one strike" e "boss exposed" esperam 3–4 quadros a mais porque a pausa de impacto do golpe recebido congela o inimigo. A troca de onda no capítulo agora espera a condição em vez de um número fixo de quadros.
- NÃO EXECUTADO — sensação no celular, vibração real e desempenho no POCO F6. Exige teste físico com o APK do workflow Ecos Android.

## Combate · Etapa 2 — postura e execução (0.4.2)

- APROVADO — ci/check.sh com Godot 4.7.2 oficial: smoke 44/0, duelo 46/0 e capítulo 268/0, a 30 e 60 quadros simulados.
- NOVOS CASOS — postura sobe por golpe, segura por 1,5 s e depois desce; postura cheia causa cambaleio; execução começa, deixa o herói invulnerável, causa 35% da vida do comum e 18% da Sentinela e termina com a escala de tempo restaurada; cambaleio termina sozinho; defesa precisa desequilibra; esquiva perfeita ativa câmera lenta curta e +50% no próximo golpe.
- CORREÇÃO DURANTE O TESTE — atacar logo após o golpe que desequilibra continuava a sequência em vez de executar. Execução passou a ter prioridade.
- AJUSTE DE TESTE — "end invulnerability" espera mais quadros porque a esquiva perfeita agora desacelera o tempo.
- NÃO EXECUTADO — sensação e legibilidade no celular.

## Combate · Etapa 3 — inimigos espertos (0.4.2)

- APROVADO — ci/check.sh três vezes seguidas (inimigos agora têm sorteio): smoke 44/0, duelo 57/0 e capítulo 268/0, a 30 e 60 quadros simulados.
- NOVOS CASOS — sorteio controlado sem três repetições e com todos os padrões aparecendo; primeiro ataque do encontro sempre simples; combo de três golpes; imbloqueável atravessa a guarda; finta não golpeia e recua; ataque atrasado; hesitação e golpes imbloqueáveis contra a guarda; sem fintas quando o herói está sem fôlego; empurrão e recuo do arqueiro; duas flechas seguidas; mira prevendo o salto.
- CI — limite do teste de duelo em ci/check.sh subiu de 1500 para 5000 quadros; a 60 fps o teste era encerrado antes de imprimir o resultado.
- NÃO EXECUTADO — legibilidade dos avisos e justiça dos padrões no celular.

## Combate · Etapa 4 — Sentinela das Ruínas em 3 fases (0.4.2)

- APROVADO — ci/check.sh duas vezes seguidas: smoke 44/0, duelo 75/0 e capítulo 268/0, a 30 e 60 quadros simulados.
- NOVOS CASOS — entrada do chefe; ritmo da fase 1 (pesado alternado com golpe rápido ou sequência de dois); rugido invulnerável da fase 2 com música mais tensa; fase 2 mais rápida; repertório das fases 2 e 3; onda de choque acerta no chão e é evitada com salto; salto esmagador acerta quem fica na sombra e é evitado saindo dela; salto interrompido volta ao chão; fase 3 convoca um Soldado uma única vez e o herói pode feri-lo; morte do chefe com câmera lenta longa, clarão, título e Soldado caindo junto.
- VALIDAÇÃO VISUAL — capturas em Linux com Xvfb e OpenGL 3, 1280×720: nome grande na entrada, barra grande no rodapé com marcas de 60% e 25% e número da fase, rugido, sombra do salto, onda e título de vitória. Corrigidos: entrada não disparava com a Sentinela em patrulha; chefe ficava no ar quando o salto era interrompido; título de vitória aparecia devagar demais.
- AJUSTES DE TESTE — a luta da Sentinela no capítulo pula a entrada e espera condições em vez de quadros fixos.
- NÃO EXECUTADO — luta completa no celular, justiça dos padrões e vencer sem dano.

## 0.4.3 · Travessias · integração sobre 410daac

- APROVADO — ci/check.sh com Godot 4.7.2 oficial. Importação, análise, inicialização e 552 verificações por perfil simulado de 30 e 60 FPS. Base 44, combate 75, capítulo 310 e travessias 123. Sem falha na revisão integrada. Uma execução anterior foi descartada porque a árvore de trabalho mudou durante a integração dos cinco commits de combate.
- APROVADO — testes com o controlador real nos 20 vãos de ida e volta e a partir do primeiro patamar dos desvios altos. Sem inimigos ou perigos ambientais antigos nesses casos, fôlego reposto entre saltos e mordida desativada no percurso geométrico. Dano, aviso, queda, quebra, retorno das pedras, deslocamento do jogador, gárgula, recompensa, repetição e proteção testados em casos isolados. Ajustes na suíte inicial para comparar deslocamento relativo na balsa e aguardar a aterrissagem após sair da borda de um desvio.
- VALIDAÇÃO ESTÁTICA — inspeção das capturas em tela virtual e dos recortes do novo atlas. Reflexos e dificuldade em aparelho real ainda não avaliados.
- BLOQUEADO — sem celular físico. NÃO EXECUTADO — partida manual do início ao fim e medição de desempenho Android.

## 0.4.4 (9) · código 209b9e5

- APROVADO localmente com Godot 4.7.2 em ci/check.sh. Importação, verificação individual dos scripts e inicialização. Em cada simulação a 30 e 60 FPS, 44 verificações básicas, 75 de combate, 328 de capítulo e 125 de travessias. Zero falhas. A frequência fixa não mede desempenho.
- A primeira execução de capítulo falhou no quarto elo da Galeria e gerou falhas em cascata na progressão. A exposição passou de 2,15 para 2,65 s. Repetição aprovada. O teste posiciona o herói por script, verifica bloqueio do portão, dano único, golpes, avanço e diário. Também se verificou ocultação e retorno da gárgula.
- VALIDAÇÃO ESTÁTICA das capturas em execução de teste no PC, com renderização por software. Conferidos o aviso, a presença da cabeça na ponte e o elo na garra. NÃO EXECUTADO em telefone. Ainda sem medida de latência ou dificuldade com controles reais.
- APROVADO em ambos os APKs locais. Verificação de assinatura com apksigner, mesmo certificado da 0.4.3, versão 9, API mínima 24, arm64-v8a, integridade ZIP e SHA-256. Instalação sobre diário anterior ainda não testada.
