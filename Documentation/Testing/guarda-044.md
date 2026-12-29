# Guarda em movimento · Fase 4

Variante local de Ecos dos Colossos 0.4.4 sobre c52352b e alterações Ritmo. Godot 4.7.2 oficial, Compatibility. Abra game/project.godot para testar no PC. A cópia de exportação usa diretório próprio e pacote Android com.wagnerromenass.ecos.guarda044. Não é necessário desinstalar outra versão. O progresso da instalação original fica separado.

## Reprodução e implementação

Na cena de percurso, o eixo de movimento da guarda continua em 32% do normal. A 72 px/s, o recorte 13 de sabre.png permanecia estático enquanto as duas botas cruzavam marcas fixas no piso. O quadro 14 serve à entrada e à resposta ao bloqueio. Não há um ciclo desenhado de caminhada defensiva. O sistema de pose em combat/pose.gd apresenta quadros inteiros e a caminhada de player/visual.gd fica oculta no combate.

Em player/player.gd o deslocamento após move_and_slide desconta o transporte horizontal da plataforma. Em combat/duel.gd apenas a guarda no piso aciona combat/guard_walk.gd. A guarda aérea usa a apresentação anterior. Os recortes rígidos reaproveitam a textura de sabre.png. Quadril, joelho e tornozelo são articulados com segmentos de comprimento fixo. A passada tem 17 px entre trocas de apoio e elevação máxima de 5,5 px. O apoio cancela o deslocamento do corpo no mesmo piso. Ao parar, o pé suspenso baixa e o peso se centraliza. A inversão mantém a fase no eixo do mundo e troca os papéis das pernas. A direção da espada acompanha imediatamente a direção do bloqueio. Não há pose intermediária frontal na folha.

## Execução e limites

- APROVADO em Linux com bash ci/check.sh. A 30 e 60 FPS fixos, 2.664 verificações de guarda e 572 anteriores por taxa. Três repetições de guarda parada, avanço, inversão, recuo na tela, parada e caminhada normal. Também foram testados parede, guarda aérea, aterrissagem, pausa e retomada.
- Em cada taxa, 729 pares consecutivos de amostras de apoio no piso plano, medidos no ponto da sola transformado para coordenadas do mundo. Máximo registrado de 0,0 px. A medição cobre o ponto de referência da bota e não todos os pixels do contorno. A diferença inicial de 0,066 px na altura da cápsula foi compensada só no desenho.
- Plataforma horizontal simulada durante 180 passos sem entrada. Elevação máxima zero e variação da fase abaixo de 0,00001 px. Testes de ritmo com limite real de 60 e 5 FPS passaram, incluindo o retorno da escala a 1,0. O painel de diagnóstico permanece inalterado.
- Vídeo sem áudio a 1×, 30 FPS e 210 quadros, gerado com passo fixo, câmera de inspeção e marcas a cada 10 px. As posições do herói coincidiram nos 21 registros comparáveis. A captura usa Mesa llvmpipe com Xvfb e não mede o desempenho do telefone. O ensaio original emitiu avisos de áudio ao fechar. A captura final terminou sem esse erro.
- NÃO EXECUTADO no POCO F6. Com o diagnóstico ligado, repetir três vezes no mesmo piso. Manter a guarda, mover o direcional nos dois sentidos, inverter sem soltar, parar e liberar a defesa. Conferir a sola em relação a uma marca do piso, a leitura da espada na virada e possíveis emendas na capa e nos joelhos. Comparar a 30 e 60 FPS. Verificar também bloqueio durante o passo e conforto do toque simultâneo.
