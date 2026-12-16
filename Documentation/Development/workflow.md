# Fluxo obrigatório

1. **Planejamento.** Consulte AGENTS.md, estado persistente e documentação pertinente. Confira branch, arquivos novos, índice e alterações locais. Aplique $game-architect conforme escopo. Divida o pedido, identifique reaproveitamento, dependências, riscos e critérios de conclusão.
2. **Desenvolvimento.** Use $godot-developer nas implementações e $world-designer no trabalho visual. Edite em incrementos verificáveis, mantendo contratos existentes.
3. **Revisão.** Leia todas as mudanças, inclusive arquivos novos. Execute `git status --short --branch`, `git diff`, `git diff --cached` e as duas variantes com `--check`. Confira versão, arquitetura, dependências e arquivos alheios. Corrija inconsistências.
4. **Testes.** Aplique $qa-tester a código e funcionalidades. Execute os casos da [estratégia](../Testing/strategy.md), corrija e teste novamente. Registre bloqueios específicos.
5. **Documentação.** Atualize contratos, decisões, funcionalidades, evidências e pendências. Finalize o [estado persistente](project-status.md) com o próximo passo.
6. **Conclusão.** Informe entrega, arquivos, testes e resultados, correções, limitações e recomendação. Pare no limite solicitado.

Use branch adequada ao fluxo do repositório e commits pequenos com mensagens descritivas quando cabíveis. Prepare diffs revisáveis e inclua critérios, riscos e evidências na descrição de PR. Respeite autorização para publicação e releases.
