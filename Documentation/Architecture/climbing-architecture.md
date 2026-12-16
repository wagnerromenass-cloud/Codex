# Escalada 2D · protótipo isolado antes do chefe

Pergunta decisiva — o jogador consegue prever a próxima pega e permanecer ligado ao braço enquanto duas partes se movem em sentidos diferentes?

## Modelo proposto

Cada parte Node2D tem pivô próprio animado por AnimationPlayer em atualização física. Um ClimbAnchor agrupa Marker2D para a pose da mão e Area2D para alcance. Expõe ID estável, vizinhos autorizados, disponibilidade, posição global e evento invalidated. A placa pode desativar ou revelar uma ligação. A raiz do jogador continua CharacterBody2D no mundo, com um único responsável pelo deslocamento.

1. **Livre → alcance.** Filtrar áreas habilitadas, alcance, direção e linha livre. Ordenar por alinhamento, distância e ID para desempate. Destacar uma única pega. Exigir comando novo e resistência positiva.
2. **Captura → preso.** Após atualizar a pose do chefe, transformar a posição local da pega para o mundo e descontar o deslocamento da mão do jogador. Verificar o caminho antes de suspender gravidade. Rejeitar captura obstruída sem cobrar custo.
3. **Preso → transferência.** Ler a direção desejada e selecionar vizinho válido. Recalcular os dois extremos globais em cada passo físico antes de interpolar. Não somar duas vezes o movimento do braço. Preservar orientação do corpo do guerreiro. Varrer o deslocamento contra chão e paredes, separando a máscara de escalada das áreas de dano.
4. **Transferência → preso.** Confirmar destino apenas se continuar ativo e alcançável. Se desaparecer, voltar à origem ainda válida e acessível ou soltar. Na ruptura da placa, manter pega independente na pedra ou emitir invalidação antes de liberar o nó.
5. **Preso → queda.** Drenar por segundo e cobrar transição uma vez. Ao esgotar, receber impacto desalojador, soltar, perder suporte ou encontrar esmagamento, desfazer vínculo uma vez, restaurar máscaras e gravidade e limitar velocidade herdada. Bloquear recaptura automática enquanto o mesmo comando estiver ativo.
6. **Recuperação.** No chão, recuperar fôlego e oferecer nova janela. Preservar placa rompida durante o encontro. Ao trocar região ou morrer, limpar referências inclusive durante transferência.

## Ensaio C1 da Fase 5

Após autorização, usar somente uma plataforma, dois segmentos articulados e três pegas, todos identificados como PLACEHOLDER de teste. Sem IA ou arte final. Ensaiar repouso, translação, rotação, inversão e passagem entre segmentos. Registrar passo, ID, reserva, erro mão–marcador e motivo de saída. Repetir com apresentação a 30 e 60 FPS mantendo o mesmo passo físico.

Critérios propostos — vinte ciclos por perfil, erro em pose presa de até dois pixels lógicos no fim do passo sem obstáculo, nenhuma deriva acumulada, travessia de parede ou dupla cobrança. O momento de exaustão deve diferir no máximo um passo físico entre perfis. Invalidar destino no meio, pausar, retomar, provocar queda e conseguir subir novamente com toque e teclado. Se falhar, corrigir ordem de atualização e colisões antes de ampliar a rota. Só prosseguir ao Guardião após aprovação registrada.
