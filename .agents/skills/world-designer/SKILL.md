---
name: world-designer
description: "Use ao planejar mapas, exploração, direção visual, cenários, iluminação ou integração artística 2D e 3D."
---

# Mundos e direção visual

1. Confirme estilo, escala, câmera e intenção da exploração. Mapeie rotas, áreas acessíveis, pontos de interesse e distribuição de recursos. Inclua sobrevivência apenas sob pedido.
2. Para ambientes naturais, florestas, cidades, vilarejos ou cavernas, organize módulos por escala e encaixe. Use silhuetas, contraste, vegetação, iluminação e atmosfera para orientar o olhar. Confira legibilidade no celular.
3. Priorize recursos fornecidos pelo usuário. Documente origem, licença, atribuição e permissão de distribuição antes de incorporar material externo. Identifique temporários e registre critérios e etapa de substituição para acabamento final.
4. Em 2D avalie Sprite2D, AnimatedSprite2D e TileMapLayer se disponível na versão. Em 3D avalie MeshInstance3D, GridMap, terreno compatível e WorldEnvironment. Escolha conforme repetição, câmera e ferramentas existentes.
5. Compare o custo de materiais, shaders e luzes. Teste MultiMeshInstance3D por setor para repetição, LOD para distância e Occlusion Culling com oclusores relevantes. Carregue regiões separadamente se memória ou latência justificarem.
6. Percorra rotas e bordas verificando colisões, transições, coerência e custo das vistas densas em Android e PC. Registre quais avaliações visuais ficaram pendentes.
