---
name: godot-developer
description: "Use ao implementar, corrigir ou integrar cenas, scripts, controles, interfaces e recursos em Godot 4 com GDScript."
---

# Desenvolvimento Godot

1. Confira versão, APIs, renderizador e contratos existentes. Localize os pontos de integração e preserve comportamento fora do escopo.
2. Componha cenas reutilizáveis 2D, 2.5D ou 3D. Separe dados em Resource quando útil, estado e regras em componentes pequenos e apresentação nos nós apropriados. Use tipagem estática quando esclarecer contratos, nomes consistentes e sinais para eventos. Evite ciclos e Autoload sem necessidade global.
3. Para gameplay, modele transições e condições de saída. Mapeie ações comuns a toque e periféricos no InputMap. Use Control, âncoras e contêineres para interfaces responsivas. Confira limites da câmera, colisões, camadas e atualização física.
4. Integre modelos, sprites, animações, iluminação e materiais verificando escala, importação e custo no celular. Use shaders apenas com benefício demonstrável. Configure somente recursos necessários.
5. Carregue sob demanda quando adequado. Trate erros e libere referências ao sair. Evite processamento ocioso e scripts monolíticos. Para salvamento solicitado, use user://, valide versão dos dados e trate arquivos ausentes ou inválidos sem perder dados válidos.
6. Revise alterações serializadas e dependências. Informe à QA quais cenários, sinais, entradas e falhas precisam de regressão.
