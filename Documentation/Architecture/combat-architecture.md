# Combate · proposta incremental

Começar pelo inimigo comum com uma antecipação, um golpe curto e recuperação punível. Ensinar alcance sem exigir escalada. Introduzir primeiro ataque leve e dano, depois defesa, esquiva, pesado e só então uma ligação leve → leve. Balanceamento configurável, sem tempos definitivos.

## Contratos

| Componente | Interface e evento | Invariante testável |
|---|---|---|
| HealthComponent | aplicar dano resolvido, health_changed e died | limitar entre zero e máximo, morrer uma vez |
| StaminaComponent | consultar, gastar, drenar por segundo, recuperar, exhausted | custo recusado não altera saldo, zero interrompe esforço |
| HitboxComponent | abrir e fechar Area2D com ID de golpe e equipe | desligar ao cancelar, ignorar o próprio time |
| HurtboxComponent | encaminhar contato com ID de alvo e região | duas áreas do mesmo alvo não duplicam o golpe |
| ArmorComponent | absorver dano por placa, armor_broken | quebra única, sem dano residual ao núcleo no mesmo golpe |
| WeakPointComponent | expor região, resolver multiplicador, weak_hit | ignorar dano ao núcleo enquanto coberto |

## Resolução no passo físico

1. A máquina de ação valida postura, custo e prioridade. Morte e interrupção prevalecem sobre novos comandos. Guardar no máximo uma intenção breve para a próxima janela válida. Limpar na pausa ou morte.
2. Preparação comunica direção. Ativar hitbox apenas na janela de contato. Na recuperação permitir combo somente em intervalo marcado. Pesado compromete mais tempo e resistência, com maior pressão sobre a placa.
3. Ordenar contatos por alvo, dando prioridade à proteção da região atingida. Descartar aliados, repetição do par golpe/alvo e esquiva invulnerável. Defesa frontal reduz dano consumindo resistência. Se insuficiente, quebrar guarda e aplicar o dano previsto para guarda rompida.
4. Resolver placa, fraqueza exposta ou corpo comum. Emitir dano, som e reação uma vez. Ataques sinalizados como desalojadores soltam o jogador atingido. Limpar IDs ao encerrar o golpe.
5. Recuperar resistência após repouso no chão. Corrida, esquiva e escalada disputam a mesma reserva. Na pega permitir golpe curto na placa ou núcleo ao alcance, sem corrida ou guarda. Recusar ataque que esgotaria a reserva de sustentação.

Verificar o último instante de invulnerabilidade, guarda pelas costas, cancelamento por dano, troca de direção e fim de janela a 30 e 60 FPS. Custos e tempos devem depender da simulação, não dos quadros desenhados.
