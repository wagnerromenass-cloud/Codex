# Ecos dos Colossos · estado persistente

## Treino A espada vira ponte • 0.4.4 (12) • Fase 4
Base cf934fa. Ensaio separado em Pausa → Treino de chefes. A ponta cravada dá acesso à primeira pega. O percurso segue pela mão móvel até o fecho do ombro. A campanha, o treino Rei da Coroa, os três treinos do Devorador e o formato dos saves são mantidos. Fase 5 suspensa. Pendente teste físico.

## Rei da Coroa • Fase 4 • 0.4.4 (11)
Base Rei da Espada 745e757. No Refúgio, quatro pontos fracos em sequência substituem os dois acertos na mesma abertura. Três plataformas temporárias ligam o piso à mão e ao salto final. Treino de chefes dá acesso independente ao Rei, além dos três treinos do Devorador. Salvo da campanha sem alteração de esquema. Fase 5 suspensa. Falta validar a dificuldade e o desempenho no POCO F6.

## Rei da Espada • 0.4.4 • Fase 4
Base Rei 1b85cf0. No portão do Refúgio o Rei crava a espada com as duas mãos. A câmera abre para manter coroa, pés e área de esquiva em cena. Mantidos os dois elos, tempos, dano e dados do aplicativo Rei. Android versionCode 10. Fase 5 suspensa.

## Rei 0.4.4 • Fase 4
Base Sinos a91b75d. Rei de Pedra no Refúgio inicial da campanha. Treino original preservado. Falta validação física no POCO F6. Fase 5 suspensa.

## Sinos 0.4.4 • prévia local da Fase 4
Base Guarda a366e4f. Devorador articulado nos trechos 1, 3 e 7. Treino em memória e diário de consulta na pausa. Ver LEIA-ME.md e Documentation/Testing/sinos.md. Próximo passo é validação física. Fase 5 suspensa. Sem publicação.

## Fase 4 · 0.4.4 (9) · O Devorador dos Sinos

- Branch development/ecos-0.4.4 sobre d2e2345. Código 209b9e5. Godot 4.7.2 Compatibility, Android ARM64.
- Objetivo desta entrega de teste — tornar o humano vulnerável e dar motivo à travessia. [Proposta narrativa](../Architecture/enredo.md) com Mara e os feridos nos dez trechos.
- Encontro obrigatório nos trechos 1, 3 e 7 em game/lab/bell_eater.gd e chapter.gd. Diário v1 com chave bells por trecho. Emboscadas em ambush.gd, patrulha em combat/sentinel.gd, travessias em route.gd. [Controles](controls.md).
- Consultar [testes](../Testing/test-results.md) e [pendências](../Testing/known-issues.md). Próximo passo é observar reação às emboscadas, leitura da garra e conforto dos saltos no telefone. Aguardar retorno. Fase 5 suspensa.

## Versão anterior · Fase 4 · 0.4.3 (8)

- **Objetivo** — tornar a travessia uma escolha entre velocidade, risco e exploração. Nova branch development/ecos-0.4.3 sobre 410daac, com a Sentinela em três fases, postura, execução e IA preservadas. Godot 4.7.2, Compatibility. A Fase 5 permanece suspensa.
- **Última implementação** — 3dfc639. Dez trechos com vinte abismos, plataformas variáveis, espinheiros, oito corridas e sete emboscadas. Três Asas de Jade por trecho. [Controles e pistas](controls.md). Principais arquivos em game/lab/route.gd, trials.gd, crossing_stone.gd, ambush.gd e chapter.gd.
- **Decisões** — manter as chaves de coleta e os marcos do diário v1. Preservar a chave de depuração local da distribuição original. Separar a variante Travessias para instalações com certificado incompatível.
- **Continuidade** — consultar [resultados](../Testing/test-results.md) e [limitações](../Testing/known-issues.md). Próxima tarefa é medir a experiência em telefone e colher exemplos de saltos injustos ou rotas repetitivas. Não iniciar a Fase 5.

## Histórico

- **Fase 2** — versão técnica 0.2.0 entregue para teste. Aguardar retorno e autorização expressa para a Fase 3.
- **Git** — Fase 1 publicada em docs/ecos-fase-1 e integrada à main no commit 2991446. Desenvolvimento em development/ecos-fase-2. Workflow aprovado em e743d7f.
- **Última entrega** — [percurso técnico](../../game/lab/course.tscn), corrida, salto, plataformas, retorno, câmera, controles PC e toque, pausa, limite de quadros e diagnóstico. APK ARM64 de depuração. Nenhum combate, progressão ou mapa definitivo.
- **Arquivos centrais** — [arquitetura](../Architecture/overview.md), [GDD](../Architecture/GDD.md), [ambiente e instalação](environment.md), [roadmap](roadmap.md) e [backlog](mvp-backlog.md).
- **Decisões** — [Godot 4.7.2, 2D, Compatibility e Android prioritário](../Architecture/decisions.md). A [REF01 preservada](art/reference/README.md) orienta toda produção artística. Desenhos atuais são PLACEHOLDER.
- **Testes** — [resultados](../Testing/test-results.md) com importação, análise GDScript, inicialização, 32 verificações a cada perfil simulado, captura Linux e APK verificado.
- **Pendências e riscos** — [limitações](../Testing/known-issues.md). Confirmar instalação e entrada simultânea, recortes, reentrada, latência, estabilidade e desempenho no POCO F6. M01 aguarda aceite físico.
- **Após autorização da Fase 3** — revisar licenças, poses, escalas, pivôs e integração de SpriteFrames conforme [manifesto](art/asset-manifest.md). Preservar a cápsula e lógica de movimento. Não iniciar automaticamente.

- **Combate 0.4.2** — plano em 4 etapas (peso, postura/execução, IA, chefe em 3 fases). Etapa 1 entregue em development/ecos-0.4.2: pausa de impacto, tremor, empurrão, faíscas, sangue em pool, câmera lenta no golpe final, recuo e vibração por golpe, constantes no topo de combat/duel.gd e combat/sentinel.gd. Etapa 2 entregue: postura em combat/vitals.gd, cambaleio dourado e execução, esquiva perfeita com bônus, barra de postura e aviso "Executar". Etapa 3 entregue: combat/tactics.gd (sorteio controlado), combos, finta, ataque atrasado, imbloqueável vermelho, arqueiro com distância, empurrão, flecha dupla e mira prevista, reação ao fôlego e à guarda do herói. Sentinela inalterada até a Etapa 4. APK direto em releases/latest/download/Ecos.apk. Etapa 4 entregue: combat/boss.gd com três fases (60% e 25%), entrada com nome e barra grande, rugidos, onda de choque, imbloqueável, salto com sombra, Soldado convocado (duel.minion) e morte com câmera lenta e título. Plano de combate concluído; aguardar teste no celular. Itens "para depois" do plano não iniciados.

Ao retomar, conferir branch, Git e instruções locais antes de editar.
