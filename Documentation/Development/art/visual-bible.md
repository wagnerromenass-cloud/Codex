# Bíblia visual · Ecos dos Colossos 2.0

A [prancha original REF01](reference/REF01.png) é obrigatória em todas as fases de produção artística e nas revisões V1. Conferir [formato e integridade](reference/README.md) antes do uso. Fantasia sombria realista em alta definição, anatomia humana natural, câmera lateral cinematográfica e produção nativa 2D. O motivo original proposto é um arco de pedra interrompido por uma lacuna vertical. Repeti-lo nas marcas protetoras e no abrigo restaurado. Evitar ornamento fino onde a leitura depende de movimento.

## Cor e composição

| Função | Amostra proposta | Segunda pista de leitura |
|---|---|---|
| aço escuro | #29313B | recorte frio nos cabelos, ombreiras e punhos |
| capa rasgada | #A63339 | bordas rasgadas assimétricas seguem a corrida |
| pedra e musgo | #746F62 e #475845 | fraturas angulares e fibras pendentes |
| pega | #EABD75 | sulco em arco aberto, brilho fixo |
| núcleo e Eco | #72DBD0 | pulso concêntrico |
| perigo | #F28B52 | expansão de sombra, postura e som |

O Refúgio usa luz quente baixa e fundo quieto. Mostrar reconstrução com uma abertura antes escura que volta a receber luz. O Pátio recebe luz fria alta da esquerda. Arcos distantes repetem o tamanho humano para revelar a escala do gigante. Reservar contraste máximo à faixa jogável. Céu quase imóvel, ruínas lentas, solo solidário à colisão e primeiro plano esparso. Nunca cobrir a mão ou a direção da onda com névoa.

## Produção e aceite

- Propor altura visível do guerreiro de 112 px lógicos em repouso, arte mestre a 2×. Aprovar vista lateral e poses extremas antes das folhas. Fixar linha dos pés e proporção da espada, conferir deslizamento e leitura a 1280 × 720.
- Desenhar por quadros capa, ataques e reação. Separar o gigante por articulações com bordas sobrepostas e sombra de contato pintada. Validar cotovelo em flexão máxima sem buracos. Fazer fissuras por troca de camada. Reservar luz 2D dinâmica ao núcleo.
- Impacto usa arco curto, lascas e poeira que dissipam antes da nova antecipação. Tremor reduzível. Barras de vida e fôlego com ícones e padrões diferentes. Menu e botões usam pedra fosca com contorno claro e texto renderizado separadamente.
- Conferir escala de cinza, movimento, toque, recortes de tela e perfil reduzido. Proibir formas simples como arte final. Todo substituto futuro recebe PLACEHOLDER, ID de destino e etapa de substituição no [manifesto](asset-manifest.md). Não há arte criada nesta fase.

## Padrão final obrigatório

Manter cabelos escuros à mostra, placas medievais detalhadas com reflexos estreitos, couro fosco nas correias, trama e peso na capa vermelha rasgada. Em ruínas, contrastar pedra porosa com juntas úmidas e vegetação agarrada às fendas. Usar perspectiva atmosférica para separar a massa do Colosso dos arcos. A paleta e os 112 px acima são hipóteses de produção. REF01 prevalece em caso de conflito.

Rejeitar pixel art, low poly, caricatura, estilo infantil, composição final com formas simples, personagens feitos só de primitivas, cenários vazios e movimento rígido ou simplificado demais. Marcadores técnicos devem ficar fora das capturas de aceite final.

## Critérios de revisão V1

Tolerâncias iniciais propostas para avaliação futura a 1280 × 720 lógicos.

| Tema | Inspeção | Condição de aceite |
|---|---|---|
| Personagem | Sobrepor vistas neutras normalizadas pela altura, depois conferir a escala de jogo | Altura de 7 a 8 cabeças em pé. Cabelo, gola, ombreira, cinto e rasgos permanecem identificáveis nas vistas em que aparecem. Metal, couro e tecido têm respostas à luz distintas. |
| Movimento | Examinar dois ciclos de caminhada e corrida e a sequência salto, impacto e subida | Pé plantado desliza no máximo 2 px no mundo durante o apoio. Joelho absorve o impacto, mão toca antes de puxar e a capa continua após a parada. Nenhum salto de pivô na repetição. |
| Ambiente | Percorrer o Pátio em ambas as direções | Pelo menos três planos distinguíveis, lajes contínuas, vegetação enraizada nas ruínas e nenhuma emenda ou cobertura do trajeto pelo primeiro plano. |
| Luz | Comparar o mesmo quadro em cor, cinza e qualidade reduzida | Sombra de contato nos apoios. Luz fria ambiente e quente localizada no braseiro. Silhueta, pega, núcleo e ameaça legíveis nos três modos quando presentes. |
| Colosso | Conferir vista geral e flexão máxima de cada junta | Na vista de escala, altura projetada proposta de pelo menos cinco guerreiros no mesmo plano. Nenhuma abertura entre peças. Mão e zona de impacto visíveis na antecipação, próxima pega visível na subida. |

## Fluxo futuro sob responsabilidade do Codex

1. Catalogar por ID as ilustrações ou sprites pré-renderizados realistas vindos do usuário, ChatGPT ou ferramenta externa. Verificar origem e licença. Trabalhar em cópias PNG com alfa, sem exigir modelos 3D.
2. Recortar sem perder cabelo, lâmina ou tecido. Testar halos em fundo claro e escuro. Restaurar a margem em células uniformes, alinhar pés ou mão guia e guardar deslocamentos de pivô antes de montar as folhas de alta qualidade.
3. Animar por quadros e peças articuladas. Na Godot, integrar planos com parallax, separar as colisões de corpo, golpe e escalada do contorno da capa e validar o encaixe com a lógica de jogo nas fases autorizadas.
4. Comparar luz e sombras 2D com e sem mapas de normais em pedra e metal. Adotar apenas se o relevo melhorar em movimento sem comprometer memória ou tempo de quadro no Android. Conferir direção da luz ao espelhar sprites. Limitar partículas de brasa, poeira e névoa sobrepostas. Otimizar texturas por região e repetir V1.
