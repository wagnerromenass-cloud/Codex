# Guardião de Pedra · Pátio das Ruínas

Gigante de pedra com musgo pendente, marcas antigas e couraça natural. Proposta de rota — mão apoiada → antebraço → ombro → placa torácica → núcleo. Fendas na placa mostram progresso. O núcleo pulsa em ritmo distinto das pegas. A câmera deve enquadrar a mão e a zona de impacto antes de aproximar.

| Estado | Ação e oportunidade | Saída |
|---|---|---|
| Despertar | pó cai, marcas acendem, apresentar escala sem dano | devolver controle antes da primeira preparação |
| Escalada | alternar golpes com apoio de mão e recuperação | primeira quebra da placa inicia ruptura |
| Ruptura da armadura | interromper ataque, abrir couraça, preservar pega na rocha | expor vulnerabilidade após concluir abertura |
| Fúria | intercalar sacudida e impacto com pausas de reentrada | vida do núcleo zerada |
| Derrota | desativar dano, liberar jogador em local seguro, emitir vitória | concluir registro da recompensa e permitir retorno |

A fase do chefe independe da postura do jogador. Uma queda durante a Fúria mantém o núcleo exposto. Em qualquer fase ativa, morte do guerreiro encerra a tentativa conforme o [GDD](GDD.md).

## Padrões propostos

- **Punho descendente.** Ombro sobe, sombra se fecha no chão e pedra range. Travar alvo antes do contato. Sair lateralmente ou esquivar. A mão fica apoiada por tempo suficiente para aproximação e primeira pega.
- **Varredura.** Cotovelo recua, dedos arrastam poeira horizontal. Saltar sobre a trajetória baixa. A recuperação deixa o braço oposto ao alcance.
- **Impacto no solo.** Duas mãos se erguem, fissuras antecipam a onda rente ao piso. Saltar a frente da onda. Manter área segura junto à mão após a passagem.
- **Sacudida na Fúria.** Musgo estica e placas vibram antes do tranco. Trocar para pega protegida ou soltar voluntariamente. Desalojar apenas pegas sinalizadas.

Escolher padrão por fase, alcance e suporte ocupado. Não encadear dois desalojamentos sem nova janela de acesso. Cada padrão percorre preparação, contato e recuperação com tempos configuráveis. Testar que existe uma rota alcançável desde o solo mesmo após perder a primeira janela.

## Vitória e repetição

Somente dano válido nas regiões vulneráveis expostas reduz a vida compartilhada do núcleo. Quebrar armadura não basta. Ao zerar, bloquear novos contatos e emitir defeated com ID da vitória. LootComponent solicita Eco de Pedra ao progresso uma vez por ID e sinaliza concessão confirmada. Em falha de gravação repetir a mesma transação. Testar golpe duplo, pausa na ruptura, derrota simultânea proposta com prioridade à vitória já confirmada e reabertura offline sem Eco duplicado.
