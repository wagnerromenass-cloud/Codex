# Ecos dos Colossos · GDD 2.0

Ação e aventura 2D nativa, câmera lateral cinematográfica, fantasia sombria ilustrada em alta definição com aparência realista conforme a [referência oficial REF01](../Development/art/reference/README.md). Single-player offline em tela horizontal. Android prioritário (POCO F6 como referência) e PC. Godot 4, GDScript, sem dependência de modelos 3D.

## Experiência central

O braço que ameaça esmagar o guerreiro também é seu caminho até o coração do gigante. O jogador lê o golpe, escapa do impacto e decide se ainda tem resistência para subir. Uma queda devolve a decisão ao chão. A habilidade está em reconhecer o momento de avançar ou soltar.

- **Escala legível.** Antecipar o perigo no enquadramento lateral, mostrar a próxima pega durante a subida e preservar a silhueta da capa vermelha contra a pedra.
- **Combate deliberado e fluido.** Combinar custo, compromisso e leitura de ataques de Soulslike com resposta rápida e encadeamentos de Hack and Slash. Toda falha deve ter causa perceptível.
- **Retorno visível.** A vitória deixa um Eco e uma mudança perceptível no Refúgio. O jogador deve reconhecer o progresso ao reabrir o jogo offline.

Blasphemous, Hollow Knight, Shadow of the Colossus e Dead Cells são referências conceituais de atmosfera, exploração, escala e ritmo. Criar identidade, composição, história e recursos próprios. Não reproduzir personagens, mapas ou material desses jogos.

## História proposta, aberta a revisão

Uma antiga civilização confiou a guarda de seus territórios aos Colossos. Uma força misteriosa os corrompeu e vários reinos ruíram. Um guerreiro de cabelos escuros à mostra, armadura medieval escura, capa vermelha rasgada e espada medieval absorve os Ecos dos gigantes derrotados. Enquanto reconstrói seu refúgio, procura a origem da corrupção. A possibilidade de os Colossos também serem vítimas permanece em aberto.

Proposta de narrativa ambiental para o Pátio — repetir a marca protetora de uma muralha no braço que a derrubou. A associação levanta a dúvida sem resolver o mistério.

## Percurso do MVP

1. Menu principal com novo jogo, continuar quando houver dados válidos e opções de áudio e desempenho. Entrar no Refúgio dos Ecos e conhecer a saída e o ponto de evolução.
2. Explorar o Pátio das Ruínas. Proposta de percurso curto com salto seguro, desvio opcional com recurso de recuperação e um inimigo comum que ensina antecipação e esquiva.
3. Alcançar a arena, observar o despertar e usar o braço como acesso. Escalar, romper a placa, atingir a região exposta e derrotar o [Guardião de Pedra](colossus-architecture.md).
4. Receber o Eco de Pedra uma única vez. Voltar ao Refúgio, aplicar uma melhoria e reconhecer a reconstrução. Proposta de MVP — um único marco persistente restaura parte do abrigo e aumenta a reserva de resistência uma vez. Valores e forma de ativação ainda abertos.
5. Salvar localmente e continuar offline. A próxima região encerra o ciclo conceitual, sem área adicional jogável no MVP. Floresta dos Esquecidos, Abismo Cristalino e Fortaleza das Cinzas ficam para depois.

Proposta de recuperação — morte reinicia o encontro pelo último ponto seguro com vida e resistência restauradas. Queda comum permite retomar a escalada no mesmo encontro. Sair durante a luta restaura o último estado seguro, sem gravar a pose do chefe.

## Limites e validação

Uma base pequena, uma região, um protagonista, um tipo de inimigo comum e um chefe. Entregar controles nas duas plataformas, interface, áudio básico e APK funcional. Excluir multiplayer, monetização, mundo aberto gigantesco, fabricação complexa e coleção de chefes. Combos extensos e gamepad ficam fora do corte básico.

A demonstração decisiva será completar o percurso, incluindo uma queda recuperável e uma retomada após fechar o aplicativo. Ver [backlog](../Development/mvp-backlog.md), [controles](overview.md), [combate](combat-architecture.md), [escalada](climbing-architecture.md) e [bíblia visual](../Development/art/visual-bible.md).

## Fase 4 · O Despertar das Ruínas · 0.4.3

Cada trecho intercala três arenas com duas travessias originais. Há espaço para aprender a janela do salto antes de misturar elevadores, embarcações de pedra, plataformas quebradiças e plantas que mordem. O caminho alto recompensa precisão e exploração. O inferior oferece uma prova de velocidade em oito dos dez trechos. A Vigília dá um intervalo sem plantas ou emboscada. Ver [pistas e recompensas](../Development/controls.md). A largura total das dez seções passou de 51.200 a 78.855 unidades lógicas. Medir tempo de jogo separadamente.

## Teste narrativo 0.4.4
[O sino dos feridos](enredo.md) liga os selos à busca por Mara. O Devorador dos Sinos intercepta o caminho três vezes. O protagonista só consegue destruir as amarras. A escalada do Guardião permanece fora deste capítulo de testes.
