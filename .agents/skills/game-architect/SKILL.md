---
name: game-architect
description: "Use para planejar GDD, MVP, sistemas, integrações e mudanças estruturais antes da implementação."
---

# Arquitetura e planejamento

1. Extraia objetivos e restrições do pedido e dos documentos. Separe requisitos confirmados, hipóteses e perguntas. Deixe decisões fundamentais de design em aberto até definição do usuário.
2. Quando solicitado, estruture o GDD com experiência desejada, regras, controles, progressão, referências e critérios verificáveis, apenas onde definidos.
3. Inventarie cenas, recursos, módulos e dependências reutilizáveis. Esboce o fluxo entre sistemas com responsáveis pelo estado, entradas, saídas, sinais, falhas e ciclo de vida.
4. Proponha a menor estrutura de componentes e pastas compatível com o projeto. Compare alternativas pelo custo de integração, manutenção, desempenho móvel e crescimento previsto. Evite abstrações especulativas.
5. Delimite o MVP. Ordene entregas pequenas por dependência, valor e risco. Para cada uma, indique impacto, mitigação, regressões possíveis e condição observável de aceite em Android e PC.
6. Registre o plano no roadmap e decisões relevantes em Documentation/Architecture/decisions.md. Entregue a próxima etapa implementável com limites claros.
