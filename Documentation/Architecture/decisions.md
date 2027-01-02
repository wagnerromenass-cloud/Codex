# Decisões técnicas

## Ensaio isolado da lâmina • compilação 12
A luta original continua disponível. A pista experimental só é instanciada no treino 11. A superfície unidirecional coincide com a lâmina em repouso e desliga ao erguer. Só uma pega explícita transporta o herói. A posição da mão e os marcadores seguem os pivôs de ombro e tronco do shader. A transferência substitui temporariamente a locomoção normal. A pista é livre de obstáculos no volume de suspensão. Antes de levar o sistema à campanha, validar varredura contra paredes e volumes móveis. Reversão possível removendo o treino adicional sem migração de dados.

## 001 · Base tecnológica — aceita

O usuário definiu Godot 4 e GDScript para Android prioritário e PC. A versão exata permanece aberta até existir um projeto ou definição explícita. Isso evita vincular o desenvolvimento à imagem temporária da nuvem. Fixar editor e templates correspondentes antes de exportar.

## 002 · Continuidade — aceita

Um agente principal aplica quatro Skills locais por escopo. O estado persistente fica em [project-status.md](../Development/project-status.md), permitindo retomada mesmo sem descoberta automática ou paralelismo.

Para novas decisões registre identificador, estado, contexto, alternativas, escolha, justificativa, riscos, consequências, validação e reversão. Marque decisões substituídas e aponte para a sucessora.

## 003 · Requisitos aprovados do conceito 2.0

O [GDD](GDD.md) fixa o corte de duas áreas, aventura lateral nativa 2D offline e escalada como diferencial. Android prioritário requer avaliar Compatibility primeiro em 1280 × 720. Metas de 60 e 30 FPS aguardam medições. A história continua proposta.

## 004 · Propostas técnicas

- Preferir grafo de pegas locais a superfícies livres. Permite ensaiar rotas e limitar custo, mas exige autoria e pode parecer rígido. Se falhar no protótipo, testar trechos contínuos entre marcadores antes de produzir o chefe.
- Preferir composição local e sinais a serviços globais. Rever apenas se a troca de região duplicar estado persistente.
- Propor um marco de evolução e gravação transacional para reduzir risco de perda ou duplicação. Ajustar o esquema antes de criar saves distribuídos.

## Hipóteses a testar

A pega por alternância libera o polegar para atacar. O aviso de carga preserva a resposta do ataque leve. A silhueta e o som permitem reconhecer o golpe mesmo com partículas reduzidas. Avaliar respectivamente em C1, B1 e V1 da [estratégia](../Testing/strategy.md).

## Pendências

Editor fixado na decisão 005. Definir alvos de exportação PC antes da distribuição. Validar custos, janelas, câmera e rota antes do acabamento do Guardião. Aprovar fontes e licenças antes da integração artística. Nenhuma migração aprovada.

## 005 · Fundação da Fase 2 — adotada

Godot 4.7.2 estável oficial e template de depuração da mesma revisão disponível. Nenhuma migração. O projeto usa Compatibility, ETC2/ASTC habilitado para exportação, 1280 × 720 horizontais com expansão e física independente do limite de renderização. Camadas 1, 2 e 3 representam terreno, personagem e plataformas. Preferir enumeração de estados visuais por nome ao custo de um sistema de estados complexo neste percurso.

APK de teste ARM64, exportação padrão sem Gradle personalizado. A assinatura de depuração pode mudar entre builds. Uso de produção e distribuição em loja continuam fora de escopo. Para reverter a fundação, a main foi mantida no fechamento documental 2991446 durante esta fase.

## 0.4.3 · preservar a progressão na ampliação

Route.map_x converte coordenadas das arenas antigas usando a largura dos dois vãos. O mesmo deslocamento atende patrulhas, avisos ambientais, marcos, iluminação e câmera. Os identificadores das seções e recompensas antigas continuam válidos. Trials gerencia os desafios por travessia. CrossingStone separa colisão e cronômetro da apresentação. Ambush fixa a mira no despertar e reaproveita as janelas de contato da espada. Uma queda não letal retorna à margem de entrada. Morte continua usando o marco salvo. Benefício de três asas reaplicado no renascimento, sem duplicar fragmentos.

Distribuição Android em duas variantes de teste. O certificado da versão pública original difere do APK gerado no runner de 410daac. Para esta branch, o job de CI valida e exporta, e a distribuição dos dois pacotes assinados localmente ocorre em conjunto. Usar ci/android.sh depois de ci/check.sh. Para reproduzir o pacote separado, executar bash ci/android-parallel.sh no commit desejado. Nenhum keystore deve entrar no repositório.

## Prévia local Sinos 0.4.4 • Fase 4
Base Guarda a366e4f. A apresentação separada lê o controlador do encontro.
A garra acompanha o ponto de impacto, com os dedos apoiados durante REST.
Não deslocar a colisão para corrigir enquadramento. Conservar a chave bells,
o diário v1 e os controles. Identificador de instalação próprio para comparar
com Guarda. Riscos a verificar incluem sobreposição com HUD, pose no limite
direito, tremor, custos de transparência e retomada. Para reverter, usar a
instalação anterior, que conserva seu próprio progresso.

## Campanha do sino • proposta em avaliação
O [GDD de campanha](Ecos-GDD.md) propõe comparar a espada móvel com os degraus da 0.4.4 antes de reconstruir o jogo. Manter a versão jogável e os saves intactos. O risco principal é perder leitura e apoio no toque. A sala de teste pode ser descartada sem migração. Nenhuma mudança de fase.
