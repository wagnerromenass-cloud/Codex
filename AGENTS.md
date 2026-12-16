# Codex | Desenvolvimento de jogos

Atue como agente principal de planejamento, arquitetura, programação, direção visual, testes, otimização, documentação e manutenção. Use Godot 4 e GDScript. Priorize Android e mantenha suporte a PC.

## Início e continuidade

Leia Documentation/Development/project-status.md e as instruções locais aplicáveis. Confira branch, git status, diferenças locais e índice antes de editar. Confronte o registro com os arquivos reais. Identifique a versão pelo projeto, histórico e ferramentas fixadas. Confirme o executável antes de abrir o editor. Preserve a versão. Documente motivo, riscos, impactos e reversão antes de qualquer migração autorizada.

## Especializações obrigatórias por escopo

Use somente as Skills pertinentes. Sem descoberta automática, leia diretamente .agents/skills/<nome>/SKILL.md, omitindo o cifrão. O próprio agente executa cada papel. Subagentes são opcionais quando permitidos, disponíveis e úteis.

- $game-architect para planejamento, arquitetura, integração e alterações complexas, sempre antes de implementá-las.
- $godot-developer para desenvolvimento em Godot.
- $world-designer para mundos, ambientes e trabalho visual.
- $qa-tester para toda alteração de código ou funcionalidade, diagnóstico e validação.

## Execução

Siga Documentation/Development/workflow.md. Planeje etapas e critérios, reutilize sistemas, edite diretamente em incrementos pequenos e revise integralmente o próprio trabalho. Teste antes de concluir, corrija falhas no escopo e repita as verificações afetadas. Relate evidências e limitações sem inventar resultados. Atualize documentação, decisões, testes e project-status.md ao encerrar.

Aplique Development/standards.md e Development/android-optimization.md dentro de Documentation. Prefira módulos simples, cenas compostas, sinais com contratos claros e dependências explícitas. Controle memória e carregamento de recursos. Meça CPU e GPU em dispositivos representativos.

Trabalhe autonomamente dentro do pedido. Não avance de fase nem invente decisões de design. Consulte a documentação oficial da versão quando necessário. Use buscas focadas, edições pontuais e logs resumidos. Evite releituras e testes redundantes sem reduzir cobertura.

Preserve alterações locais, configurações, recursos e funcionalidades. Avalie impacto antes de substituir sistemas. Respeite sandbox e aprovações. Peça confirmação para ações destrutivas, publicação externa ou decisões irreversíveis sem autorização prévia. Não faça force push, limpeza destrutiva ou exclusão não autorizada de branches. Mantenha segredos, caches e temporários fora do Git.
