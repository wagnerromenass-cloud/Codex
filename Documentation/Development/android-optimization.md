# Android e PC

Priorize celulares intermediários e avançados. Inclua POCO F6 entre as referências futuras e teste também um modelo intermediário. Defina metas por gênero, carga e complexidade. Onde viável, busque 60 FPS estáveis (cerca de 16,7 ms por quadro), com perfis de qualidade e alternativas sustentáveis.

1. Avalie Compatibility primeiro. Compare Mobile apenas diante de limitação visual ou gargalo reproduzível. Exija necessidade comprovada para Forward+. Compare capturas da mesma cena antes de reduzir qualidade.
2. Defina um percurso repetível com vista densa, transições e uso prolongado. Registre versão, aparelho, SO, resolução, perfil, duração e condições térmicas. Compare tempos de quadro típicos e piores percentis, CPU, GPU, RAM, cargas, temperatura e bateria conforme instrumentos disponíveis.
3. Se limitado pela GPU, isole resolução interna, transparência, sombras, iluminação, materiais e shaders. Ajuste texturas e geometria ao tamanho aparente. Teste LOD, MultiMesh e oclusão observando objetos visíveis e chamadas de desenho.
4. Se limitado pela CPU, investigue processamento ocioso, frequência de atualizações, física e filtros de colisão. Adote pooling apenas se o ganho compensar RAM retida e reinicialização de estado.
5. Em picos de memória, acompanhe alocações, referências e nós órfãos após entrar e sair de regiões. Compare carregamento assíncrono e descarregamento por região. Verifique travamentos ao concluir cargas.
6. Teste toque simultâneo, áreas seguras, proporções e escalas de interface. Valide teclado, mouse e controles físicos quando aplicáveis. Repita no PC e em aparelho real após cada alteração relevante. Registre apenas medições observadas.

## Cenário de referência de Ecos dos Colossos

Começar em 1280 × 720 lógicos horizontais. Comparar perfis de 60 FPS (16,7 ms) e 30 FPS (33,3 ms), mantendo física, custos e sinais de perigo. Repetir do Refúgio até o impacto com pó e núcleo iluminado. Separar partida fria, retorno e sessão prolongada. Registrar quedas sustentadas e aquecimento no POCO F6 e num intermediário.

Recortar transparência ociosa e separar atlas por região. Medir overdraw de névoa e planos sobrepostos. Reduzir primeiro partículas decorativas, sobreposição de luzes e sombras dinâmicas. Preferir sombras pintadas. Suspender animações decorativas fora de tela mantendo lógica de perigos e âncoras ativas. Comparar picos de RAM antes e após descarregar o Pátio. Verificar autonomia em sessões de mesma duração, brilho e carga inicial equivalentes. Nenhum perfil foi medido.
