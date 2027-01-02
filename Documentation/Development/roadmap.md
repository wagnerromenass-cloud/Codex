# Roadmap · Ecos dos Colossos

## Prova da espada • revisão 12
Prova curta do apoio e da subida, com quatro argolas, disponível no treino isolado. O próximo critério é observar jogadores descobrindo a corrida, a captura e o ataque no POCO F6. Não substituir a luta da campanha até validar o resultado.

Fase 0 concluída em wagnerromenass-cloud/Codex. Fase 1 integrada na main. Fase 2 implementada em development/ecos-fase-2, aguardando teste físico. Fases seguintes dependem de autorização. Cada saída abaixo exige evidência nos [resultados](../Testing/test-results.md).

| Fase e objetivo | Depende de | Tarefas | Risco e resposta | Aceite | Testes |
|---|---|---|---|---|---|
| 0 · Infraestrutura | destino confirmado | instalar instruções, Skills e documentação | perda de contexto, manter estado | 16 arquivos originais sincronizados | YAML e árvore Git |
| 1 · Planejamento e GDD | 0 e conceito 2.0 | delimitar MVP, arte, arquitetura e ensaios | escopo excessivo, limitar a duas áreas | 17 documentos centrais coerentes e REF01 verificada, sem implementação | D1 |
| 2 · Fundação técnica | 1 e autorização | fixar editor, avaliar Compatibility, movimento, salto, câmera e toque | entradas presas, limpar por dedo | percurso técnico jogável nas duas plataformas | I1 |
| 3 · Produção artística | 2 e direitos | aprovar guia, integrar folhas e planos, estudar pivôs | retrabalho, adiar rig final até C1 | poses legíveis e camadas sem costura | V1 |
| 4 · Combate | 2–3 | vida, fôlego, dano, inimigo, defesa e ataques em incrementos | dano repetido, ID por golpe | vencer inimigo e sobreviver por esquiva | B1 |
| 5 · Guardião e escalada | 4 | primeiro C1, depois articulação final, placa e núcleo | deriva, interromper integração se C1 falhar | queda recuperável e vitória única | C1 e G1 |
| 6 · Mundo e progressão | 5 | unir Refúgio e Pátio, Eco, evolução e save | duplicação, gravação transacional | retorno offline preserva melhoria | S1 |
| 7 · Áudio e interface | 6 | menu, HUD, pausa, mix e indicadores finais | pistas só sonoras, redundância visual | ciclo completo com áudio desligado e ligado | I1 e V1 |
| 8 · Otimização e testes | 7 e aparelhos | medir perfis, corrigir e repetir regressões | aquecimento, reduzir custo decorativo | relatório por aparelho e perfil, sem bloqueios críticos | P1 e regressão |
| 9 · Compilação e distribuição | 8, presets, SDK e templates | gerar APK e build PC, conferir hashes e artefatos | divergência de versões, fixar ferramentas | instalação limpa e ciclo offline aprovado | X1 |

Usar builds internos de teste quando autorizados nas fases anteriores. Publicação externa de versões exige autorização própria.

### Fase 4 · revisão 0.4.3

Comparar o aprendizado no Refúgio, o ritmo da Ponte e a precisão do Portão. Observar retornos à margem, tempo entre tentativas, rotas evitadas e a leitura do aviso quando há arqueiro na margem. Aguardar avaliação do capítulo antes da próxima fase.

## Estudo de campanha • sem mudança de fase
Consultar o [plano de produção](../Architecture/Ecos-GDD.md). Primeiro ensaio proposto em cena isolada com uma espada, duas pegas e queda recuperável. A Fase 5 continua suspensa.
