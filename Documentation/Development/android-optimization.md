# Android e PC

Priorize celulares intermediários e avançados. Inclua POCO F6 entre as referências futuras e teste também um modelo intermediário. Defina metas por gênero, carga e complexidade. Onde viável, busque 60 FPS estáveis (cerca de 16,7 ms por quadro), com perfis de qualidade e alternativas sustentáveis.

1. Avalie Mobile primeiro e Compatibility para ampliar cobertura. Justifique Forward+ com requisitos visuais e medições no hardware alvo. Compare capturas da mesma cena antes de reduzir qualidade.
2. Defina um percurso repetível com vista densa, transições e uso prolongado. Registre versão, aparelho, SO, resolução, perfil, duração e condições térmicas. Compare tempos de quadro típicos e piores percentis, CPU, GPU, RAM, cargas, temperatura e bateria conforme instrumentos disponíveis.
3. Se limitado pela GPU, isole resolução interna, transparência, sombras, iluminação, materiais e shaders. Ajuste texturas e geometria ao tamanho aparente. Teste LOD, MultiMesh e oclusão observando objetos visíveis e chamadas de desenho.
4. Se limitado pela CPU, investigue processamento ocioso, frequência de atualizações, física e filtros de colisão. Adote pooling apenas se o ganho compensar RAM retida e reinicialização de estado.
5. Em picos de memória, acompanhe alocações, referências e nós órfãos após entrar e sair de regiões. Compare carregamento assíncrono e descarregamento por região. Verifique travamentos ao concluir cargas.
6. Teste toque simultâneo, áreas seguras, proporções e escalas de interface. Valide teclado, mouse e controles físicos quando aplicáveis. Repita no PC e em aparelho real após cada alteração relevante. Registre apenas medições observadas.
