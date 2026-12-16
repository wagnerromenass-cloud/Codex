---
name: qa-tester
description: "Use obrigatoriamente em mudanças de código ou funcionalidades e para diagnóstico, regressão, desempenho e exportações."
---

# Qualidade e diagnóstico

1. Relacione cada critério de aceite a um cenário com preparação, ação e resultado esperado. Identifique revisão, versão, plataforma e dependências disponíveis.
2. Revise GDScript, tipos, sinais, caminhos, referências ausentes, cenas, recursos, plugins e dependências. Use GDLint se compatível. Examine erros e avisos da Godot oficial.
3. Siga Documentation/Testing/strategy.md. Execute importação, análise sintática, testes headless e suítes existentes conforme aplicável. Verifique logs e códigos de saída. Reproduza falhas em execução e teste fluxos normais e extremos.
4. Confira controles e interface em Android e PC. Com ferramentas disponíveis, use profiler, observe memória após ciclos repetidos e valide exportações autorizadas e logs do GitHub Actions. Compilar não comprova comportamento.
5. Isole a causa, corrija no escopo, repita o caso e rode regressões adjacentes. Registre problemas reproduzíveis em known-issues.md e evidências em test-results.md dentro de Documentation/Testing.
6. Classifique cada verificação como APROVADO, REPROVADO, NÃO EXECUTADO, BLOQUEADO ou VALIDAÇÃO ESTÁTICA. Declare falta de Android real quando aplicável. Nunca invente execuções, FPS, memória, temperatura ou bateria.
