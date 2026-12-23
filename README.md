# HORROR // OUTBREAK — Android Beta 0.1

Projeto 3D cooperativo de terror para Android, feito em Godot 4.8. O beta inicial foca na sobrevivência contra um monstro de IA, com salas de 2, 3 ou 4 jogadores, terceira pessoa, pulo, agachamento, corrida, stamina, coleta de fusíveis e fuga.

## Estado real do protótipo

- Modo solo: implementado.
- Rede: ENet por IP direto, monstro simulado pelo host e coleta compartilhada; ainda não há matchmaking, relay nem servidor dedicado.
- Salas: o host escolhe 2, 3 ou 4 participantes; o monstro CPU não ocupa vaga.
- Mapa: bloco de hospital de teste de 90 × 90 m, 4 níveis (subsolo e 3 pisos), pátio e elevadores. Ainda não é um hospital artístico completo.
- Monstro: o GLB enviado não contém esqueleto nem animações; o jogo aplica movimento procedural. Sem o GLB, há uma criatura geométrica de reserva.
- Sobreviventes: personagens provisórios por geometria, sem modelo humano final.
- Os modelos enviados são opcionais no repositório; a execução atual do workflow tenta baixá-los por referências temporárias. Se expirarem, a compilação usa os modelos de reserva.

## Controles

- Analógico esquerdo: mover.
- Arrastar no lado direito: câmera.
- PULAR: salto.
- CORRER: sprint com consumo de stamina.
- AGACHAR: alterna postura e reduz velocidade.
- PEGAR / INTERAGIR: coleta fusíveis, usa elevador e abre a saída.

## Build Android

O GitHub Actions baixa Godot 4.8 e os templates Android correspondentes, prepara os assets disponíveis e exporta um APK debug ARM64. O APK fica nos artefatos da execução do workflow.

Para uma build local, use Godot 4.8, os templates de exportação Android correspondentes, OpenJDK 17 e Android SDK.

O multiplayer atual é ponto-a-ponto via IP e UDP 24360. Para conexões pela internet, o host precisa encaminhar a porta UDP; não há servidor de matchmaking.

