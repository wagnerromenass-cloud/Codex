# Padrões de desenvolvimento

- Siga o [guia oficial de GDScript](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html) selecionando a versão usada. Preserve convenções locais. Para código novo use snake_case em arquivos, funções e variáveis, PascalCase em classes e nós e CONSTANT_CASE em constantes.
- Tipifique interfaces úteis. Valide entradas, referências e retornos de operações de arquivo. Inclua contexto nos erros sem expor dados privados.
- Mantenha uma responsabilidade por componente. O pai coordena filhos e injeta dependências. Prefira chamadas diretas para comandos locais e sinais para fatos observáveis. Defina emissor, argumentos e ouvintes. Evite conexões duplicadas ao reentrar na cena.
- Diferencie recursos compartilhados e estado mutável por instância. Evite caminhos absolutos frágeis, ciclos e estado global sem justificativa.
- Antes de adicionar plugins, confira necessidade, versão, origem, licença, suporte Android/PC e manutenção. Fixe a revisão e documente remoção e testes. Preserve UIDs necessários. Exclua caches .godot/, builds, chaves e configurações privadas do versionamento.
- Em alterações de cena confira referências, diferenças de maiúsculas em caminhos, importações e mudanças incidentais do editor.
