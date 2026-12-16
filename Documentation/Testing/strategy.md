# Estratégia de testes e CI/CD

Para cada requisito registre cenário, resultado esperado, plataforma, revisão, comando, evidência e resultado observado. Inclua limites, erros e regressão de integrações. Use APROVADO para execução que atende ao critério, REPROVADO para falha observada, NÃO EXECUTADO para caso sem execução, BLOQUEADO para impedimento identificado e VALIDAÇÃO ESTÁTICA para inspeção sem executar o comportamento.

## Com projeto disponível

Confirme a versão e execute na pasta de project.godot. Defina SCRIPT como caminho de um script real. Confira opções em godot --help.

```sh
godot --headless --editor --import
godot --headless --check-only --script "$SCRIPT"
```

Revise logs de importação, erros, avisos, caminhos e dependências. Repita a análise para scripts aplicáveis e rode o executor de testes adotado com limite de tempo. Teste abertura, transições, entradas, pausa e retorno quando pertinentes. Valide imagem, áudio, toque, periféricos e desempenho em execução gráfica. Reproduza falhas e repita o caso após a correção.

## GitHub Actions futuro

Não há workflows locais. Antes de configurar, audite os existentes no destino. Com autorização e projeto disponível, aproveite as verificações existentes.

1. Em PR e push para a branch de integração, use permissões mínimas, runner controlado, actions fixadas por SHA e ferramentas com versões exatas e hashes verificados. Registre commit, versões e plataforma nos logs.
2. Em checkout limpo, valide dependências, GDLint compatível, importação e scripts. Execute testes automatizados e headless. Faça o job falhar em erros de log confirmados, saída inválida ou timeout. Preserve logs sanitizados mesmo em falhas.
3. Após aprovação dos testes, se autorizado, use matriz para APK de depuração e PC conforme presets reais. Instale templates da mesma versão. Use `godot --headless --export-debug "$PRESET" "$OUTPUT"` com diretório existente. Confira artefato, instalação e inicialização em cada alvo.
4. Anexe logs, relatórios e binários permitidos com nome contendo plataforma, versão e SHA, checksum e retenção limitada. Isole assinatura em ambiente protegido com secrets, sem credenciais em PRs externos, caches, logs ou artefatos.
5. Exija verificações aplicáveis e revisão antes de integrar. Registre testes manuais pendentes. Distribuição pública exige autorização separada.

## Matriz de aceite · conceito 2.0

| Caso | Método e estímulo | Resultado exigido |
|---|---|---|
| D1 | inspecionar diff, YAML, links, tabelas e escopo | 17 documentos centrais, ficha e original REF01 com SHA-256 válido, nenhuma implementação |
| I1 | testar teclado/mouse e três dedos, pausa, perda de foco e recortes | comandos independentes, câmera segura, nenhuma ação retida |
| V1 | comparar capturas em movimento, cinza e qualidade reduzida, sem áudio | distinguir herói, pega, ameaça e núcleo, sem emendas |
| B1 | simular contato duplicado, guarda insuficiente, esquiva e toque curto/longo | dano único, custo consistente, ataques distinguíveis e latência registrada |
| C1 | executar [ensaio isolado](../Architecture/climbing-architecture.md) | verificar tolerância de pose, quedas e retomada antes de G1 |
| G1 | perder primeira janela, romper placa, cair, voltar e vencer | estados em ordem, nova rota disponível e uma vitória |
| S1 | repetir vitória, interromper gravação e corromper cópia atual | restaurar último estado válido, sem duplicar Eco |
| P1 | repetir [percurso de desempenho](../Development/android-optimization.md) | registrar tempos, memória, temperatura e autonomia com limitações de coleta |
| X1 | instalar APK e build PC em ambiente limpo, desligar rede e reiniciar | menu, ciclo completo e retomada offline funcionais |

Para CI futura, separar validação e importação em checkout limpo, suíte headless de B1, C1, G1 e S1 com simulação controlada, exportações Android e PC e armazenamento dos artefatos por SHA. As partes visuais e de toque desses casos continuam manuais. I1, V1, P1 e X1 exigem evidência em hardware. Registrar modelo, versão do sistema, build, perfil e passos. Bloquear integração diante de regressão reproduzível nos casos obrigatórios da fase. Nenhum workflow ativado nesta etapa.

## V1 · Comparação com a referência oficial

Quando houver execução gráfica disponível, registrar capturas reais do jogo no PC e em Android, com e sem HUD. Incluir repouso, ciclo completo de corrida, salto e impacto, subida de plataforma, panorama do Pátio, punho apoiado e flexão máxima. Usar sequência de quadros para movimento. Anotar build, dispositivo, resolução, zoom e perfil. Se uma captura for impossível, registrar a limitação.

Comparar lado a lado com a seção correspondente de [REF01](../Development/art/reference/README.md) pela [matriz visual](../Development/art/visual-bible.md). Identificar cada evidência como CONCEITO ou CAPTURA REAL. Para cada diferença registrar critério, arquivo e quadro, desvio observado, impacto, ajuste proposto e nova captura nas mesmas condições. Exemplo hipotético — se a capa ocultar a pega, ajustar a pose do tecido e repetir a transferência. Não extrair medições da prancha. Reservar desempenho ao ensaio P1 com instrumentação real.
