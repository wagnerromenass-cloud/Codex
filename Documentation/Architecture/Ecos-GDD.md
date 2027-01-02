# Ecos dos Colossos
## O sino dos feridos
Proposta de campanha completa • Documento de game design • Edição 01

Godot 4 • Ação e aventura lateral em 2D • Android e PC • Um jogador • Offline

Base de análise 0.4.4 (11), a00b4b3. A campanha a seguir é uma proposta de direção. As capturas mostram a prévia existente. Nenhuma nova mecânica foi implementada nesta edição.

# 01 / Direção
## A espada vira uma ponte
O Rei ergue a espada. Você mergulha atrás de um pilar. A lâmina atravessa a ponte e para a um passo da sua capa. A pedra começa a ceder. Você corre pelo fio da espada em direção às mãos dele.

### A primeira vez que o jogador olha para baixo
O Rei tenta arrancar a arma. O chão inclina. O jogador se prende à guarda e a câmera acompanha a subida. Lá embaixo, a ponte inteira cabe no espaço entre dois dedos. A carroça de Mara ainda está atravessando. Soltar agora é cair na frente dela. Segurar custa o pouco fôlego que sobrou.

### A promessa de jogo
Cada colosso muda o espaço onde se luta. Saber aonde ir depende de ler a intenção dele. A vitória deixa uma passagem, um abrigo ou uma rota de fuga que o jogador pode percorrer. A escala precisa sobreviver ao toque do dedo na tela.

### A decisão de produção
Manter o jogo lateral, o guerreiro de capa vermelha, os controles e a campanha de Mara. Reconstruir primeiro o encontro do Rei em uma cena isolada. Só investir nos demais gigantes depois que correr sobre a espada em movimento for divertido e legível no celular.

# 02 / Estrutura
## Uma noite antes da cheia
A água está subindo. Mara ficou com os feridos na margem baixa. Seu irmão levou o sino para guiá-los pela estrada alta. Três pancadas significam “estou aqui”. A Guarda conhece o sinal.

### Rota da campanha
I   Refúgio inicial • 25–35 min • Abrir a estrada sob o Rei de Pedra.
II   Ponte destruída • 25–35 min • Desviar o Devorador e descobrir os grilhões.
III   Pátio antigo • 30–40 min • Encontrar a carroça e mover o Carregador.
IV   Passagem sombria • 35–45 min • Seguir os canos e libertar o Devorador.
V   Santuário • 20–30 min • Reunir os feridos e descobrir a ordem da Guarda.
VI   Portão do Colosso • 15–25 min • Vencer a Sentinela e abrir o canal.

### Ritmo e formato
Meta inicial de 2h30 a 3h30 para a rota principal, sem contar tentativas extras. Os dez trechos existentes comportam sessões de 5 a 10 minutos entre marcos. Oferecer uma pausa de observação depois de cada grande impacto. Deixar o jogador escolher quando sair do abrigo.

### A água como relógio
A cheia avança quando uma passagem é aberta. Marcas molhadas nos muros revelam o nível anterior. O jogador pode explorar ou morrer sem condenar os refugiados fora da tela. Corridas locais começam com uma ruptura visível e têm reinício curto.

# 03 / Abertura
## Os primeiros dez minutos
### 00–02 min • A resposta
Na tela inicial, o vento move a corda do sino. Novo jogo, Continuar, Treino de chefes e Opções ficam acessíveis por toque ou controle. Em Novo jogo, a tela clareia com a mesma corda na mão do protagonista. Mara bate três vezes na lateral da carroça. O jogador responde com Interagir. Um garoto repete o sinal ao longe.

### 02–05 min • Uma montanha respira
O herói já está sob controle. Cruzar uma soleira, saltar uma fenda rasa, subir num corrimão. Entre dois arcos, pássaros levantam voo. O que parecia uma torre gira a cabeça. O sino no cinto vibra. Quem esperar verá o Rei acompanhar a carroça com os olhos.

### 05–08 min • O preço do som
A primeira pedra cai numa ponte vazia. A segunda marca o chão à frente do jogador. Um arco intacto indica abrigo. O caminho inferior acolhe quem errar o salto. Uma corrente solta permite ensaiar a pega a poucos centímetros do piso. A primeira queda é segura.

### 08–10 min • Uma escolha pequena
Um guarda protege a escada. Aparar abre sua defesa. Quem subir pelo telhado pode evitá-lo e soltar a escada pelo outro lado. O jogador abre uma grade e vê a carroça entrar no túnel. Pela fresta, a espada do Rei desce e fecha a saída. Surge o título sobre a lâmina enquanto o jogador continua andando.

# 04 / Sistema
## O corpo do jogador
### No chão
Direcional para andar, borda para correr, salto com memória de comando e tolerância na saída da borda. Manter como referência da prévia 225 e 415 unidades por segundo, impulso vertical de 730 e gravidade de 1.750. Um salto ideal sobe cerca de 152 unidades. Para a primeira rota obrigatória, limitar desníveis a 110 e testar a distância horizontal com caminhada e corrida.

### Ação e resposta
Toque em Ataque encadeia até três cortes. Segurar prepara um golpe pesado que rompe a proteção de um guarda. Defesa no instante do contato permite contra-atacar. Uma estocada colossal atravessa a guarda e mostra uma marca de piso partida. Uma onda rente ao solo pede salto. Uma investida curta permite esquiva lateral.

### Ao alcance de uma pega
No ar, pressionar Defesa perto de uma argola destacada prende a mão. Um toque basta para permanecer. Inclinar o direcional escolhe o próximo apoio. Salto lança o corpo na direção escolhida. Esquiva solta. Ataque curto só atinge um fecho próximo quando há uma mão livre. Impedir que o mesmo toque de soltura cause nova captura.

### Fôlego como decisão
Hipótese para teste com reserva de 100. Ficar pendurado consome 6 por segundo, transferir custa 10 e um corte curto custa 13. Uma sacudida anunciada cobra 18 se o jogador se firmar. Em piso estável, recuperar 24 por segundo após 0,4 s. Abaixo de 25, a mão muda de pose. A próxima pega segura fica em destaque.

# 05 / Combate
## Ler, escapar, conquistar altura
### O que o gigante sabe
O chefe observa a posição e a altura do jogador. Durante a preparação pode acompanhar o alvo. Ao firmar o pé ou tensionar a corrente, trava o destino do ataque. A sombra no chão para junto. Depois desse instante nenhuma correção secreta acompanha a esquiva.

### Alternância com intenção
Na primeira passagem, ensinar cada golpe isoladamente. Depois escolher sequências pela posição. Longe, o Rei espalha escombros. Perto, avança o joelho. Na arma, tenta girar o punho. Evitar repetir a mesma resposta três vezes. Cada sequência termina com um apoio alcançável, mesmo quando o jogador perdeu a abertura anterior.

### Tempo para decidir
Pontos de partida em segundos de simulação. Preparação de 0,9 a 1,4 s, alvo fixo por pelo menos 0,55 s antes do impacto e recuperação de 1,6 a 3,4 s. Para ataques combinados, terminar a esquiva anterior antes de exigir um novo comando. Nunca sobrepor ameaças que ocupem todas as saídas.

### Como se vence
Cada fecho admite um acerto decisivo por abertura. O metal se parte, o corpo muda de postura e uma rota fica disponível. Errar conserva os fechos já quebrados nessa tentativa. Golpes no granito produzem faíscas frias. O alvo válido vibra, solta pó dourado e responde com uma nota curta. O jogador aprende pela reação do corpo.

# 06 / Capítulo I
## O Rei de Pedra
Trecho 1 • O Despertar das Ruínas. No horizonte, o Rei ainda protege a estrada que lhe mandaram fechar. Sinos pequenos presos ao pulso o forçam a obedecer.

### Primeiro fecho • Tornozelo
O Rei arrasta a perna sobre a ponte. Uma pedra cai antes do pé e revela a direção da passada. Recuar para o vão entre os pilares ou esquivar através da sombra. Quando o calcanhar assenta, cortar o grilhão. A perna dobra e a mão livre se apoia no aqueduto.

### Segundo fecho • Guarda da espada
Uma pisada solta uma onda. Saltar, pousar fora da fissura e esperar a estocada. A lâmina entra no tablado com a guarda encostada na varanda. Correr pelo metal até o primeiro rebite. Atacá-lo libera a corrente do punho. Quem chegar tarde vê a arma subir e pode saltar de volta à varanda.

### Terceiro fecho • Manopla
A mão se fecha em duas etapas. Agarrar a argola durante a primeira, cruzar o dorso quando os dedos se abrem e cortar o fecho do pulso. Quem ficar sem fôlego pode descer pela corrente solta e respirar no parapeito quebrado. A segunda tentativa começa a partir desse atalho.

### Quarto fecho • Coroa
O Rei encosta o ombro na torre e tenta arrancar a argola. Usar o balanço para saltar ao elmo. A corrente da testa se estica quando ele olha para a carroça. Um corte a separa. O Rei ergue a própria ponte caída enquanto o jogador conduz os últimos metros da travessia. O primeiro Eco restaura o guincho do Refúgio.

# 07 / Coreografia
## Uma chance de mudar de plano
### Exemplo jogável • A espada presa
0,00 s — Ombro recua, joelho dobra, areia cai da guarda.
0,65 s — A sombra prende o alvo. Um abrigo continua visível à esquerda.
1,25 s — A espada atinge a ponte. O som chega junto com o contato.
1,50 s — Lascas param de ferir. A face superior passa a sustentar o herói.
2,10 s — O Rei faz força. O punho sobe primeiro e o fio começa a inclinar.
3,40 s — A argola fica à altura da mão de quem avançou pela espada.
4,10 s — A lâmina perde apoio. O jogador preso sobe com ela.
4,80 s — A mão do Rei abre e revela o fecho ou o caminho de volta.

### Teste de distância
Uma corrida útil de 1,9 s permite percorrer cerca de 788 unidades a velocidade constante. Reservar margem para aceleração e decisão. A primeira argola fica a 300 unidades da base, alcançável andando. Uma segunda, a 545, oferece atalho para quem corre. Medir o percurso ao longo da lâmina inclinada.

### Recuperar o erro
Se a ponta sair do piso com o jogador no meio, oferecer uma última pega na cruzeta e mostrar o telhado de queda. Se ele optar por cair, devolver o controle antes da aterrissagem. Não exigir um salto para fora da tela.

# 08 / Capítulo II
## A ponte que foge
Trechos 2 e 3 • Aqueduto partido e Arcos suspensos. A cauda do Devorador cruza o vale antes que o pescoço alcance a ponte. O som dos sinos se desloca da direita para a esquerda.

### Aqueduto partido
O jogador avista três braseiros na margem oposta. Tocar um sino suspenso chama uma plataforma de contrapeso e também atrai a criatura. Um ensaio seguro mostra a garra pousando onde o som ocorreu. Na travessia seguinte, escolher entre acionar o sino e correr ou alcançar o contrapeso pela base molhada.

### Arcos suspensos
A serpente arranca uma seção do caminho. O jogador pode correr pela arcada superior enquanto ela desaba ou descer por uma corrente para uma passagem de manutenção. Quem cair chega à rota inferior. Um arco intacto reúne os dois caminhos antes do ataque seguinte.

### O encontro termina em fuga
Atrair a garra para um arco vazio. Quando as unhas atravessam a pedra, subir por uma corrente, alcançar o primeiro sino cravado e romper a presilha. A criatura recua com dor. Outro sino continua tocando no pescoço. Pela primeira vez o jogador reconhece no metal a mesma marca da Guarda que viu no portão.

### Consequência
O badalo solto abre o desvio da carroça. Na margem, uma corda foi cortada por dentro. Três pancadas vêm de um cano enterrado. A câmera deixa o jogador caminhar até o som sem mensagem de objetivo por alguns segundos.

# 09 / Capítulo III
## A praça que anda
Trechos 4 e 5 • Praça dos estandartes e Tribuna caída. O Carregador das Casas é um novo colosso proposto. Ele atravessa o fundo com um bairro inteiro amarrado às costas. Janelas acesas denunciam moradores.

### Perceber a mudança
O jogador encontra a carroça de Mara carregada de grilhões. A roda está presa a um trilho. Ao puxá-la, o trilho sobe junto com toda a praça. As fachadas permanecem verticais, mas o aqueduto ao fundo afunda. A estátua da praça é a ponta do cajado do Carregador.

### Lutar contra o desequilíbrio
A cada passada, telhados pendem e uma carroça de ferro desliza pela rua. Primeiro, usar o freio no alto de uma sacada. Depois, deslocar dois contrapesos para lados opostos. Um guarda tenta soltar o freio. Derrubá-lo com um aparo ou prendê-lo atrás de uma grade inclinando o piso.

### A decisão de altura
Na passada longa há tempo para correr pelos telhados até a trava do ombro. Na curta, usar o corrimão e suportar o balanço. Uma falha derruba o jogador no toldo da praça. O primeiro contrapeso travado permanece. O segundo libera o cajado e muda a direção do passo seguinte.

### Desfecho
O Carregador se ajoelha ao lado do Pátio e as casas voltam a tocar o chão. Uma escadaria de serviço revela pegadas de crianças e um cano que responde ao toque. O Eco do Passo põe o elevador do Refúgio em movimento.

# 10 / Capítulo IV
## O Devorador dos Sinos
Trechos 6 e 7 • Poço das vozes e Galeria submersa. O jogador agora conhece a ferida. Precisa alcançar o sino do pescoço sem chamar a criatura para onde se escondem os feridos.

### Poço das vozes
Bater nos canos localiza três grupos pelo eco. Cada resposta acende uma pequena lamparina atrás da grade. Abrir duas válvulas drena o poço. A terceira inunda a rota curta e ergue uma balsa acima dos dentes da serpente. O jogador pode voltar por uma escada lateral.

### Duas garras, uma criatura
A garra distante arranca o teto. Poeira denuncia a faixa de queda. A próxima cerca a balsa e fecha a saída baixa. Usar o sino da viga vazia para provocar uma mordida. Quando a mandíbula se prende, a corrente entre o ombro e a viga vira uma rampa. Uma falha devolve o jogador à balsa.

### A corrida sobre o dorso
As escamas se fecham em sequência antes de uma onda percorrer o corpo. Cruzar duas placas, prender-se ao espigão e esperar a onda passar. A cauda distante desaparece sob a água na mesma direção. O sino do pescoço só abre quando a corrente estica. Cortar o cabo e saltar para o contraforte.

### Depois do último toque
Deixar a água e a respiração dominarem o som. O Devorador olha para a capa, aproxima a cabeça e passa por baixo da balsa. Ele sustenta a travessia até a margem. O Eco do Bronze abre o atalho do canal. O jogador ainda controla o caminhar durante o silêncio.

# 11 / Capítulo V
## O custo do sinal
Trechos 8 e 9 • Vigília e Altar do crepúsculo. O Santuário é a primeira vista do vale a partir da altura dos gigantes. Na parede, a linha da cheia já cobre o desenho da antiga estrada.

### Vigília
O trecho 8 não tem emboscada. Andar entre leitos, reconhecer a criança que repetiu as três pancadas e observar os feridos usando tábuas do carro como macas. Um banco permite descansar e rever o mapa. A mensagem de Mara está amarrada ao sino vazio. “Não toquem o sino.”

### O que a Guarda fez
Proposta de revelação para este jogo. A Guarda desviou o Devorador das cisternas da cidade alta usando sinos na margem baixa. Grilhões mantinham os colossos a serviço das comportas. Uma ordem escrita identifica quem autorizou o desvio. O selo é idêntico ao do primeiro guarda.

### Altar do crepúsculo
Um pelotão continua preparando o toque final. Usar as vigas superiores para cortar a corda ou enfrentar o capitão junto ao tambor. As duas soluções deixam a corda no chão. O jogador a recolhe para abrir manualmente o portão. Sem essa ação, a cena mostra o nó solto e a manivela distante no mesmo quadro.

### O instante antes de partir
Na varanda, os três gigantes ocupam profundidades diferentes. O Rei mantém a ponte erguida, o Carregador abaixa os telhados e o Devorador acompanha a água. Ao fundo, uma lanterna segue contra a multidão. Mara voltou para buscar os últimos.

# 12 / Capítulo VI
## A última guarda
Trecho 10 • Portão do Colosso. O obstáculo final é uma pessoa capaz de ordenar o desastre. A Sentinela controla o portão, a corrente e o último martelo do sino.

### Primeiro movimento • Duelo
A Sentinela usa lança longa, escudo e investida. O arco da lança pede defesa precisa. A investida deixa o escudo preso no piso se for evitada junto à grade. Duas aberturas permitem quebrar as presilhas. Quem se afasta demais vê o capitão correr para o martelo e pode interceptá-lo pela passarela.

### Segundo movimento • O vale responde
A Sentinela solta o contrapeso. O Rei segura a muralha, o Carregador encosta um telhado na torre e o Devorador passa por baixo do canal. Sobre as costas dele, o jogador cruza a lâmina de água, sobe pelo cabo do martelo e corta a última amarra. Se cair, volta à base da torre com o escudo já quebrado.

### Terceiro movimento • Abrir à mão
A manivela gira em três avanços. Interagir inicia cada avanço. Soltar para aparar, esquivar ou saltar a água conserva os dentes já travados. No segundo avanço a Sentinela perde a lança. No terceiro, o jogador precisa largar o punho e usar a corda recolhida no altar para impedir que a grade recue.

### A última ação
O portão abre a altura de uma criança. Por baixo, vê-se uma lamparina caída. Três pancadas soam do outro lado. O jogador bate no cano. A resposta vem do lado de dentro. Mara passou pela abertura e está empurrando a grade com ele.

# 13 / Epílogo
## Quando a água baixa
### A travessia
O jogador mantém o controle e anda ao lado da última maca. Uma roda emperra no desnível. Interagir baixa a pequena rampa aprendida no começo. Desta vez, a criança que antes repetiu o sinal guia a fila. A Sentinela, desarmada, segura a outra ponta da corda.

### A última imagem jogável
Mara pendura o sino sem badalo no alto do Refúgio. O Rei solta a ponte depois que todos passam. Por um segundo, a mão aberta ocupa o mesmo lugar da espada na primeira vista do vale. O jogador pode andar até a borda. A água reflete os gigantes se afastando em três direções.

### Créditos
Ao sentar no banco, o protagonista coloca a espada no chão. Mara senta ao lado dele e bate três vezes na madeira. O jogador responde. O título retorna. Durante os créditos, pequenos quadros mostram os destinos dos abrigos encontrados. Permitir pular e rever a sequência pelo menu.

### Depois dos créditos
Continuar abre o Refúgio reconstruído ao amanhecer. O diário permite revisitar trechos e treinar encontros sem desfazer o resgate nem duplicar recompensas. Uma página reúne a ordem da Guarda e o mapa das ruas inundadas. A promessa foi cumprida mesmo se faltar uma pista opcional.

# 14 / Progressão
## Um lugar para voltar
### Mudanças permanentes
Eco de Pedra restaura o guincho e uma rota segura de subida. Eco do Passo liga o elevador ao Pátio. Eco do Bronze abre o canal de retorno. As pessoas usam essas obras à vista do jogador. O estado do Refúgio pode ser reconhecido mesmo com a interface desligada.

### Escolha de preparação
Em cada banco, equipar uma vantagem entre as já descobertas. Pedra reduz o custo de suportar a primeira sacudida. Passo recupera fôlego ao aterrissar depois de uma transferência. Bronze prolonga uma vez o aviso de um sino. A rota obrigatória precisa ser possível sem nenhuma vantagem.

### Exploração opcional
Em cada região, esconder uma memória curta e um atalho. Fragmentos de jade restauram detalhes do abrigo e liberam uma variação visual da capa. Asas, brasas e coletáveis da prévia continuam registrados. Não exigir uma coleta perfeita para abrir o portão ou conhecer o destino de Mara.

### Morte e salvamento
Marcar a entrada da arena, cada trecho concluído e cada transformação do Refúgio. Ao morrer, devolver curas e fôlego ao estado de entrada no marco. Uma queda comum preserva fechos rompidos. Uma derrota reinicia o encontro, exceto em marcos internos explícitos. Ao suspender no Android, pausar e limpar toques. Após encerramento forçado, restaurar o último marco seguro.

# 15 / Interface
## Jogar com dois polegares
### Android horizontal
À esquerda, direcional ajustável com zona morta e opção de corrida alternável. À direita, Salto e Ataque sob o arco natural do polegar, Defesa e Esquiva acima. Em uma pega, Defesa vira Firmar e Esquiva vira Soltar. Exibir Interagir perto de objetos seguros. A cura fica afastada do salto.

### PC e controles
A e D movem, Shift corre, espaço salta, J ataca, K defende ou agarra, L esquiva ou solta, F interage e H cura. Permitir remapeamento e oferecer equivalentes para controle. Uma ação de cada vez com a mão direita deve bastar para a subida obrigatória.

### Informação durante a luta
No topo esquerdo, vida, fôlego e curas. No alto central, objetivo curto. O perigo aparece no mundo. Faixa serrilhada no piso pede salto, fenda vertical pede evasão e argola dupla indica pega. O fecho vulnerável tem anel que se esvazia. Afastar cabeças e pontos decisivos dos botões e das bordas do aparelho.

### Acessibilidade
Tamanho e opacidade dos controles, modo canhoto, alto contraste, legendas de direção sonora, vibração opcional e redução de flashes e tremor. Assistência opcional amplia janelas e reduz o consumo em repouso. Separar assistência de limite de FPS. Conservar a velocidade da simulação em ambos os modos.

# 16 / Direção audiovisual
## O peso chega antes do golpe
### Distância
No horizonte, reduzir contraste e deixar o gigante cruzar dois planos de montanhas. A poucos quarteirões, mostrar aves, janelas e estandartes passando diante do corpo. No contato, manter visível a conexão da articulação com o tronco. O mesmo arco de pedra reaparece abaixo do joelho durante a escalada.

### Câmera
Na leitura da arena, testar o herói com 9–13% da altura útil da tela. Na escalada, aproximar para 15–19% e manter o próximo apoio no sentido do salto. Abrir o plano antes do ataque. Estabilizar a câmera durante a janela de precisão. Se o destino sair do quadro, retardar a ação do chefe até a leitura voltar.

### Animação e arte necessárias
Rei com pés, quadril, tórax, pescoço, mãos e espada rígida ligados por pivôs. Desenhar vistas específicas de agarrar, ajoelhar e abrir a mão. Carregador com casas, freios e carroças em planos separados. Devorador com cauda, segmentos sobrepostos, ombros e braços ligados às duas garras e sinos pendulares. Para o herói, produzir alcance, suspensão, troca de mão, esforço, queda e pouso inclinado.

### Som e resposta tátil
O ombro range antes de a espada cortar o vento. O impacto tem pedra seca e um segundo estrondo distante. Dar às três pancadas uma assinatura audível no alto-falante do celular. Substituir graves inaudíveis por ferragens e deslocamento de cascalho. Usar música original em camadas de descoberta, perseguição e alívio. Deixar o resgate respirar sem trilha.

# 17 / Engenharia
## O que vale reconstruir
### Preservar a base
Manter a Godot 4.7.2, GDScript, os dez trechos de route.gd, movimento de player.gd, ações de duel.gd, controles, diagnóstico, treino e diário. A prévia já oferece quatro alvos e três degraus no Rei. O salto seguinte de qualidade depende de um apoio que se mova junto à anatomia.

### Substituir por etapas
Em uma cena de teste, trocar os degraus fixos de king_duel.gd por um trecho de lâmina e duas pegas. Um pivô dirige a arte e a colisão da espada. Atualizar a pose na física, publicar apoios em coordenadas globais, resolver a captura, mover o jogador uma única vez e só então desenhar e enquadrar. Evitar colisão alinhada apenas à textura deformada pelo shader.

### Falhas e compatibilidade
Ao perder um apoio, invalidar a ligação, restaurar gravidade e máscara, limitar a velocidade herdada e bloquear nova captura até soltar o comando. A câmera nunca desloca o alvo físico. Separar o estado transitório do braço dos dados duráveis do capítulo. Ler uma cópia do save antigo em teste e converter o indicador bells já concluído em encontro resolvido. Nunca substituir o arquivo original na experiência.

### Desempenho
Metas de quadro de 16,7 ms a 60 FPS e 33,3 ms a 30 FPS. Registrar percentil 95 do tempo real de quadro, FPS, escala de tempo e razão entre tempo simulado e real. Comparar a mesma sequência com efeitos completos e reduzidos. Reduzir névoa, partículas e transparências distantes antes de cortar poses de aviso ou alterar a física.

# 18 / Produção
## A primeira prova jogável
### A • Uma lâmina cinza
Construir uma sala de 90 segundos. Um Rei em silhueta, um golpe, dois apoios, uma queda recuperável e um fecho. Correr, agarrar, subir com o braço e romper o metal. Repetir com o mesmo herói e os degraus da prévia. Comparar quantas pessoas entendem o percurso sem explicação.

### B • Uma luta completa
Se a primeira prova funcionar, produzir poses de transição, câmera, impactos e o novo desfecho do Rei. Conservar o treino anterior como referência. Testar os dois sentidos, captura no último instante, recuo, saída do aplicativo, morte durante a transferência e repetição. Se a subida falhar, devolver o jogador à varanda e revisar a pega antes de criar outros chefes.

### C • Campanha e cortes
Prototipar a praça móvel e o corpo da serpente separadamente. Depois ligar os dez trechos, as três obras do Refúgio e o resgate. Se o custo da praça exceder o orçamento, limitar o bairro a uma rua inclinável com dois freios. Preservar a descoberta de que o chão está vivo. Deixar rotas extras e cosméticos para depois.

### D • Critério para continuar
Meta exploratória com cinco jogadores novos. Quatro devem descobrir a primeira pega em até três tentativas e explicar por que caíram. No POCO F6, jogar 20 minutos, repetir a subida três vezes por limite de FPS e comparar com PC. Sem câmera lenta deliberada, a mesma sequência deve durar o mesmo tempo dentro de 2%. Nenhum avanço de fase está autorizado por este plano.

# 19 / Referência
## O que existe e o que muda
### Base observada
A prévia Rei da Coroa 0.4.4, compilação 11, inclui o Rei no Refúgio, os encontros do Devorador, o treino, a Sentinela, os indícios de Mara e o indicador de desempenho. As imagens de combate desta edição vêm de capturas do jogo. O panorama de abertura combina a arte do vale e a pose do Rei do projeto.

### Propostas desta edição
A travessia pela espada, a escalada articulada, o Carregador, a praça móvel, o resgate em cena, a função dos três Ecos e a resolução da ordem da Guarda são propostas. O primeiro trecho conserva o Rei da compilação atual. A presença do Devorador no início passa a ser um presságio sonoro. A personagem Mara continua sendo a irmã do protagonista.

### Fontes do projeto
Documentation/Architecture/GDD.md • intenção e recorte inicial.
Documentation/Architecture/enredo.md • história do sino e da cheia.
Documentation/Architecture/climbing-architecture.md • apoios móveis.
game/lab/route.gd e chapter.gd • percurso, pistas e progressão.
game/lab/king_duel.gd e king_strike.gd • luta atual e pose.
game/player/player.gd e game/combat/duel.gd • movimento e ações.

### O que o teste precisa responder
Depois de tirar a interface e o texto de ajuda, o jogador vê a espada cravada e pensa “eu consigo subir por ali”? Se ele descobrir isso sozinho, o instante em que o Rei erguer a mão será o começo da aventura.
