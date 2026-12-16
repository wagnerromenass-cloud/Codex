# Arquitetura 2D proposta · Ecos dos Colossos

Especificação futura. Ainda não existem cenas, plugins ou scripts. Agrupar cenas, recursos e scripts por funcionalidade. Extrair componentes compartilhados só quando reutilizados. Uma raiz de sessão compõe os módulos e injeta referências locais. Sem barramento global ou Autoload obrigatório. Comandos diretos solicitam ações, sinais notificam fatos já ocorridos.

## Contratos e testes de integração

| Sistema | Responsabilidade e interface | Dependência e saída | Prova mínima |
|---|---|---|---|
| Game Core | iniciar, pausar, retomar e encerrar sessão | coordena mundo, progresso e save, emite session_changed | reiniciar sem ouvintes duplicados |
| Player Controller | consumir intenção, mover CharacterBody2D, aplicar gravidade | consulta combate e escalada, emite motion_changed | salto não se repete ao segurar |
| Combat System | resolver golpe e custo | componentes locais, damage_resolved | um dano por alvo e golpe |
| Climbing System | selecionar pega, mover e soltar | âncoras e resistência, grip_changed | queda devolve controle |
| Colossus AI | escolher padrão e comandar pose | máquina de estados e placas, phase_changed | derrota cancela ataques |
| World System | carregar região, posicionar e descarregar | ID de ponto seguro, region_ready | retorno sem nós órfãos |
| Progression System | conceder Eco e melhoria por ID | dados de vitória, progression_changed | repetir evento não duplica saldo |
| Save System | gravar e restaurar instantâneo versionado | dados simples sob user://, save_finished | arquivo inválido preserva cópia válida |
| UI System | menu, HUD, pausa e toque via Control em CanvasLayer | lê sinais de estado, envia intenções | HUD correto ao recarregar |
| Audio System | tocar música, ambiente e efeitos em canais separados | recebe impactos e transições | uma confirmação por impacto, pausa coerente |

## Composição e ciclo de vida

Node2D organiza região e partes articuladas. Se a versão fixada oferecer TileMapLayer e Parallax2D, usar para colisão modular e planos distantes. Alternativa com StaticBody2D e planos Sprite2D deslocados pela câmera. Camera2D segue com margem, limites e antecipação suave. No chefe, abrir o quadro para o impacto, aproximar na pega e incluir o próximo destino. Nunca deslocar colisão com tremor visual.

AnimatedSprite2D para sequências desenhadas, Sprite2D para peças e AnimationPlayer para poses. Introduzir AnimationTree apenas se as transições exigirem mistura. PointLight2D local sob orçamento. Resources personalizados imutáveis descrevem ataques, custos e padrões. Estado mutável por instância. StateMachine controla entrada, atualização e saída, aceita uma transição válida por passo e rejeita reentrada. Testar interrupção durante troca.

Ao sair, cancelar pega, ataques e entradas, desconectar ouvintes da região e liberar recursos. Carregar a próxima área com transição e posicionar só após region_ready. Se falhar, voltar ao menu preservando o último save.

## Persistência proposta

Registro com versão, região segura, checkpoint, IDs de chefes vencidos, Ecos concedidos e melhorias aplicadas. Persistir vitória e recompensa na mesma gravação. A melhoria requer o Eco registrado. Salvar após vitória, evolução e passagem segura. Validar tipos, limites e IDs, gravar temporário, reler e substituir mantendo backup. Em falha, sinalizar e permitir nova tentativa. Nunca sobrescrever versão desconhecida. Reconstruir a sessão em ponto seguro sem referências de cena.

## InputMap compartilhado

| Intenção | Android horizontal | Teclado e mouse |
|---|---|---|
| move_left/right, climb_up/down | joystick esquerdo com zona morta | A/D e W/S |
| run | extensão máxima do joystick | Shift |
| jump | salto | Espaço |
| attack | toque leve, manter para pesado | botão esquerdo com mesma duração |
| guard | segurar defesa | botão direito |
| dodge | esquiva | Ctrl |
| grab | toque alterna agarrar e soltar | E |
| pause | pausa em canto seguro | Esc |
| interact | botão contextual fora da arena | F |

Proposta de ataque — iniciar preparação ao pressionar, confirmar leve ao soltar antes do limiar e sinalizar carga pesada ao cruzá-lo. Testar latência antes de fixar. Reservar vínculos futuros de gamepad nas mesmas ações.

Capturar cada dedo por índice até soltura ou cancelamento, sem transferir ações ao deslizar entre botões. Limpar entradas na perda de foco e pausa. Separar toque de mouse emulado para evitar duplicação. Ancorar HUD e botões à área segura, testar 16:9, 20:9 e 4:3 com recortes e três dedos. Preservar altura lógica e ajustar câmera para não esconder o aviso de impacto.
