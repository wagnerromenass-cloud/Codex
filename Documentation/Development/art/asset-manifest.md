# Manifesto gráfico · MVP

## Ensaio da espada
king_bridge.png (1536 × 1024) e climb.png (1254 × 1254), gerados para o projeto a partir de king_sword.png e hero.png. O primeiro é dividido em planos pelo shader blade_climb.gdshader. Uma região de king.png completa a couraça atrás do braço. O segundo tem quatro poses de captura, transferência, apoio e ataque, com pivôs de mão explícitos. Revisar a separação dos planos no aparelho.

## Rei da Coroa
A malha de king_sword.png usa a guarda como pivô para alinhar punho e lâmina. A pose ocupa 685 unidades. Os degraus usam a pedra de ruins.png, com a borda dourada indicando a superfície. Os pontos vulneráveis reutilizam o elo em bell_trail.png. Sem novas texturas.

## Rei da Espada
king_sword.png, 1254 × 1254 com transparência, gerado a partir de king.png. Pose de corpo inteiro, com juntas de quadril e ombro em king_strike.gdshader. Uma única malha mantém a silhueta contínua. A arte da travessia continua em king.png.

## Rei 0.4.4
Arte gerada a partir da referência visual do jogador. king.png reúne corpo, braço, braçadeira e punho. king_valley.png é o cenário sem gigante fixo. Uso no Refúgio inicial da campanha.

Propostas de produção. Caminhos relativos à futura pasta res://art/. Dimensões em pixels por quadro ou peça. Origem em coordenadas normalizadas a partir do canto superior esquerdo. Para conjuntos entre chaves, expandir um arquivo por nome. Quadros por clipe na ordem indicada. P0 indica leitura ou interação essencial, P1 indica acabamento previsto no MVP. Licença pendente impede distribuição.

| ID | Caminho planejado | Descrição visual | Dimensões | Alfa | Animação | Quadros | Origem | Licença | Prioridade | Estado |
|---|---|---|---|---|---|---|---|---|---|---|
| H01 | hero/{idle,walk,run,jump}.png | cabelo escuro exposto, aço, couro e capa vermelha rasgada | 384×320 | sim | folhas por clipe | 6/8/8/6 | 0.5,0.9 | pendente | P0 | planejado |
| H02 | hero/{light,heavy,guard,dodge}.png | arco de espada e proteção | 512×320 | sim | quadros | 6/10/3/7 | 0.5,0.9 | pendente | P0 | planejado |
| H03 | hero/{grab,climb,fall,mantle}.png | mãos, capa suspensa e subida à plataforma | 384×384 | sim | quadros | 3/8/4/8 | mão guia 0.6,0.2 | pendente | P0 | planejado |
| H04 | hero/{hurt,death,land}.png | recuo, queda e impacto com as mãos | 384×320 | sim | quadros | 3/8/6 | 0.5,0.9 | pendente | P1 | planejado |
| E01 | enemy/{idle,advance,strike,hurt,death}.png | inimigo comum de silhueta curva | 320×320 | sim | quadros | 4/6/8/3/6 | 0.5,0.9 | pendente | P0 | planejado |
| G01 | guardian/{torso,head,leg_l,leg_r}.png | pedra antiga com musgo | 1536×1536 | sim | articulação | 1 por peça | junta 0.5,0.2 | pendente | P0 | planejado |
| G02 | guardian/{arm,forearm,hand}_{l,r}.png | braço segmentado com sulcos | 1024×1024 | sim | articulação | 1 por peça | junta 0.5,0.15 | pendente | P0 | planejado |
| G03 | guardian/plate.png | placa intacta, fissurada e partida | 640×640 | sim | estados | 3 | 0.5,0.5 | pendente | P0 | planejado |
| G04 | guardian/core.png | núcleo turquesa | 384×384 | sim | pulso | 6 | 0.5,0.5 | pendente | P0 | planejado |
| G05 | guardian/grip.png | pega em arco dourado | 128×96 | sim | fixa | 1 | 0.5,0.5 | pendente | P0 | planejado |
| W01 | world/{refuge,court}/sky.png | céu quente ou frio | 2560×1440 | não | estática | 1 | 0,0 | pendente | P1 | planejado |
| W02 | world/{refuge,court}/{far,floor,near}.png | arcos monumentais, lajes e vegetação nas juntas | 2048×1440 | sim | planos | 1 por plano | 0,0 | pendente | P0 | planejado |
| W03 | world/refuge/repair.png | abertura restaurada | 768×768 | sim | troca | 1 | 0.5,1 | pendente | P1 | planejado |
| W04 | world/court/{banner,brazier}.png | estandarte carmesim e braseiro de pedra | 512×768 | sim | folhas | 6/8 | 0.5,0 e 0.5,1 | pendente | P1 | planejado |
| F01 | fx/{slash,dust,wave}.png | corte, pó e onda de impacto | 384×256 | sim | quadros | 4/6/6 | 0.5,0.75 | pendente | P0 | planejado |
| U01 | ui/actions.png | joystick, salto, ataque, defesa, esquiva, pega, pausa, interação | 160×160 | sim | atlas | 8 | 0.5,0.5 | pendente | P0 | planejado |
| U02 | ui/{health,stamina,panel}.png | barras e painel de menu | 512×128 | sim | recorte | 1 por item | 0,0 | pendente | P0 | planejado |
| U03 | ui/{echo,recovery}.png | Eco de Pedra e recurso de recuperação | 128×128 | sim | fixa | 1 por item | 0.5,0.5 | pendente | P1 | planejado |

Fluxo por ID — planejado → revisão visual → direitos verificados → integrado → validado no aparelho. Registrar autor, fonte, termos, data, permissão de redistribuição e atribuição. Para IA externa registrar ferramenta, versão e termos de uso. Exportar atlas em linhas conforme limite do aparelho, sem assumir que toda a sequência cabe em uma linha. Nenhum arquivo gráfico ou placeholder entregue.

## Vínculo com [REF01](reference/README.md)

A [imagem original REF01](reference/REF01.png) está arquivada e orienta obrigatoriamente todos os 18 grupos planejados. É referência conceitual fora do inventário jogável. Consultar a ficha vinculada acima para formato, origem e SHA-256. H01–H04 devem ser revisados contra o retrato, as cinco poses de ação e a vista traseira de controle. W01–W04 reproduzem a profundidade e o contraste térmico da faixa inferior. G01–G05 seguem a monumentalidade da silhueta distante, preservando o desenho próprio do Guardião. U01–U03 excluem telemetria ilustrativa.

Para W04 usar pivô superior central no estandarte (0.5,0) e base central no braseiro (0.5,1). Se aprovadas em ensaio, gerar variantes de normais com sufixo _normal para pedra e metal, idênticas em dimensões, recorte, ordem e pivôs ao PNG correspondente.

## Integração futura sobre o PLACEHOLDER da Fase 2

Consultar [REF01](reference/REF01.png) obrigatoriamente. Provisórios em game/ — player/visual.gd (silhueta articulada), lab/backdrop.gd (arcos, torres e montanhas), lab/course.gd (piso e bandeiras), ui/controls.gd (interface) e lab/icon_placeholder.svg. Fora dos 18 grupos finais. Nenhum recorte de REF01 é usado na execução.

No futuro, preparar res://art/hero/{idle,walk,run,jump,fall,land,mantle}.png pelos grupos H01, H03 e H04. Montar res://art/hero/hero_frames.tres com clipes homônimos. Associar ao filho Visual/Frames de player/player.tscn. Compensar o pivô de cada folha para manter os pés na origem, preservando alinhamento da mão na subida. O adaptador atual exibe o desenho provisório quando falta um clipe. Antes da integração final, manter land até o término do impacto e tratar mantle apenas quando existir transição de borda. Não alterar a cápsula para acompanhar a capa.

### Recursos integrados na 0.4.3

TR43 · game/art/trials.png · 1254 × 1254 RGBA · P0 · atlas original gerado com ImageGen para o projeto. Nove recortes com coordenadas em crossing_stone.gd. Plataforma com cristal e pedra rachada ancoradas na superfície, asa centrada, três poses de espinheiro ancoradas na raiz e três da gárgula (repouso, asas altas e baixas) com pivô de ataque ajustado. Rever recortes e fluidez na escala do telefone antes da produção comercial.

## DEV-044 · Devorador dos Sinos

`game/art/toll.png` · atlas RGBA 1254 × 1254 de arte original gerada por IA para o projeto. Prioridade alta, integrado em teste. Duas poses da cabeça e duas da garra com sinos. Origem da garra no centro inferior. Recortes em `lab/bell_eater.gd`. Pendente revisão de autoria/licença para uso comercial e quadros intermediários de dedos, mandíbula e correntes para acabamento final.

## SINOS-044 • Folhas da serpente
Arte gerada por IA a partir dos estudos do projeto e das referências fornecidas.
bell_heads.png traz três poses de cabeça e pescoço. bell_limbs.png contém ombro,
tronco, braço, antebraço e garras. bell_trail.png reúne cauda, sino, elo e
corrente. bell_omen.png é a silhueta do selo e do menu, importada a 1024 px.
As quatro folhas estão em game/art. A antiga toll.png permanece no projeto.
Revisar os direitos de distribuição antes de uma publicação comercial.
