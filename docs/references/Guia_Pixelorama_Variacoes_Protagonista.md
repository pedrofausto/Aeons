# Guia — Variações do protagonista no Pixelorama (olhos × cabelo)

Documento de passagem para a IA que opera o Pixelorama via MCP.

Escrito do ponto de vista de game design: **o que** fazer, **por que**, **com quais arquivos** e
**o que não fazer**. Todos os caminhos são relativos à raiz do repositório
`/home/pedro/Workspace/Aeons`.

---

## 1. O jogo em 1 minuto

**Aeons** é um RPG tático feito em **Godot 4.7** (renderizador de compatibilidade, OpenGL 3.3),
inspirado em Ogre Battle.

- Batalhas em arena **2.5D**: sprites de pixel art em billboards sobre um piso em perspectiva.
- O jogador cria um **protagonista** na tela de criação (`core/ui/ProtagonistSelect.tscn`), escolhendo
  **traje** e **penteado**.
- O protagonista aparece em três lugares:
  - na **arena** (sprites de movimento);
  - nos **diálogos** (busto/dorso, à esquerda da caixa de texto);
  - na **pré-visualização** da criação.
- Estilo: **pixel art 16-bit**, contorno escuro de 1 px (#0D1117), paleta limitada, luz do alto à
  esquerda, fundo transparente nos arquivos finais.

**Trajes** (ids do código, em `core/ui/avatar/AvatarOptions.gd`):

| Traje | id | Pasta da arte |
|---|---|---|
| Artista Marcial | `artista_marcial` | `martial` |
| Manto Imperial (Robe de General) | `robe_general` | `robe` |
| Armadura de Batalha | `armadura_completa` | `armor` |
| Hanfu de Jade | `hanfu_jade` | `jade` |

---

## 2. Onde estamos (estado atual da arte)

Toda a arte pintada atual saiu de **geradores de imagem por IA** e foi recortada por scripts Python
(`tools/protagonist_art/`). Os problemas que motivam este trabalho:

1. **A cor do cabelo é aplicada no jogo por máscara + shader** (`HairTint`, máscaras
   `*_hairmask.png`). Isso causou vazamentos: roupa clara pintada de cabelo, mechas que escapavam
   da máscara. Por isso a cor foi **travada em preto**.
2. **Olhos e gênero não variam**. A arte tem os olhos já pintados, e a tela de criação esconde
   esses seletores (`LOCKED_EYE_COLOR`, `LOCKED_GENDER` em `AvatarOptions.gd`).
3. **A IA não mantém consistência**: rosto que muda entre penteados, armadura que vira túnica,
   sprites copiados entre células, cabelo cinza ou azulado em alguns quadros.

**A nova direção** é parar de gerar arte nova por IA e **editar à mão, no Pixelorama**, a partir de
poucos modelos limpos. As variações de cor passam a ser **pintadas nos próprios pixels** (cor
"assada"), e não aplicadas pelo shader. É isso que queremos partir quase do zero.

---

## 3. Modelos de partida (use estes e só estes)

Critério de escolha:
- **cabelo escuro**;
- **sem vazamento de cor** (a cor do cabelo não invade pele nem roupa);
- **traje fiel** em todos os quadros;
- **mesmo rosto** no busto e nos sprites.

Cada modelo tem três peças:

| Peça | Arquivo | Formato |
|---|---|---|
| **Busto/dorso** (diálogos) | `hair_<id>_bust.png` | 192 × 192 px, fundo transparente |
| **Poses** (pré-visualização e base) | `hair_<id>_poses.png` | 7 quadros de 256 × 256 numa tira (1792 × 256), pés em y = 244. Ordem: parado, guarda, golpe, corrida 1, corrida 2, salto, agachado |
| **Folha de batalha** (arena) | `hair_<id>_4x4.png` | 1024 × 1024, 4 × 4 quadros de 256 px. Linhas: parado, corrida, ataque, dano |
| **Sequência de combate** (quando houver) | `hair_<id>_combat.png` + `.json` | quadros de 256 px; o `.json` diz linha e número de quadros de cada animação (idle, guard, run, attack, special, hit, defeat, dodge, cast, jump, victory) |

> Os pixels das poses, da folha 4×4 e do combate são **ampliação ×2 sem filtro** do desenho
> original: cada pixel "de arte" é um bloco 2 × 2. Respeite isso ao pintar, pintando sempre blocos
> 2 × 2.

### 3.1 Masculinos (coque alto + cabelo longo, preto-azulado)

| Traje | Busto | Poses | Folha 4×4 | Combate |
|---|---|---|---|---|
| Artista Marcial | `core/ui/art/protagonist/martial/hair_coque_longo_bust.png` | `…/martial/hair_coque_longo_poses.png` | `…/martial/hair_coque_longo_4x4.png` | — |
| Manto Imperial | `core/ui/art/protagonist/robe/hair_coque_longo_bust.png` | `…/robe/hair_coque_longo_poses.png` | `…/robe/hair_coque_longo_4x4.png` | `…/robe/hair_coque_longo_combat.png` (sem corrida nem dano próprios) |
| Armadura de Batalha | `core/ui/art/protagonist/armor/hair_coque_longo_bust.png` | `…/armor/hair_coque_longo_poses.png` | `…/armor/hair_coque_longo_4x4.png` | `…/armor/hair_coque_longo_combat.png` |
| Hanfu de Jade | **não existe** modelo masculino | — | — | — |

Referência extra para o rosto masculino:
- `eras/act_01_tianxu/art/characters/variations/hair_variants_martial_male_8x.png`: 8 bustos
  masculinos bons. **Os sprites dessa prancha estão errados** (todos com coque, copiados).
- `docs/references/ref_protagonista_masculino_celula.png`: a célula de referência.

**Hanfu de Jade masculino:** não existe; ele é **montado** no Pixelorama conforme a seção 3.3-C.

### 3.2 Femininos (cabelo escuro)

| Traje | Penteado | Busto | Poses | Folha 4×4 | Combate |
|---|---|---|---|---|---|
| Artista Marcial | Rabo de Cavalo | `core/ui/art/protagonist/martial/hair_rabo_de_cavalo_bust.png` | `…_poses.png` | `…_4x4.png` | `…/martial/hair_rabo_de_cavalo_combat.png` |
| Manto Imperial | Longo Solto | `core/ui/art/protagonist/robe/hair_longo_solto_bust.png` | `…_poses.png` | `…_4x4.png` | — |
| Armadura de Batalha | Trança Longa | `core/ui/art/protagonist/armor/hair_tranca_bust.png` | `…_poses.png` | `…_4x4.png` | — |
| Hanfu de Jade | Meio-Preso | `core/ui/art/protagonist/jade/hair_meio_preso_bust.png` | `…_poses.png` | `…_4x4.png` | — |

Notas:
- `jade/hair_coque_longo_*` também é feminino e tem combate, mas o cabelo dele é **castanho-escuro**.
  Serve como **referência de tom** para o cabelo marrom (seção 5), não como modelo.
- Três modelos precisam de **correção prévia** antes de gerar variações (seção 3.3): os masculinos
  `coque_longo` (auditoria de vazamento), o rabo de cavalo do Artista Marcial (reflexos azuis) e o
  Hanfu de Jade masculino (inexistente).

### 3.3 Correções prévias (fazer ANTES da seção 4)

A saída de cada correção é um **modelo corrigido**, salvo em
`core/ui/art/protagonist_v2/<genero>/<pasta_traje>/base_<peca>.png`. As 6 variações da seção 4
partem desse `base_*`, e não do original. Modelos que não precisam de correção também ganham um
`base_*`, que é uma cópia exata do original, para que todos os modelos sigam o mesmo fluxo.

#### A) Masculinos `coque_longo` (Marcial, Manto, Armadura): auditar e limpar vazamentos

Esses modelos nunca passaram pela auditoria. Faça nesta ordem, **em cada quadro** de cada peça:

1. **Inventário da rampa do cabelo.** No busto, leia os pixels do topo da cabeça (o coque) com
   `get_pixels`: é a área com certeza só de cabelo. Liste as cores distintas e ordene-as por
   luminosidade. Essa é a "rampa de referência" do cabelo do modelo.
2. **Mapa de suspeitos.** Varra o quadro inteiro procurando essas cores **fora da região da
   cabeça e das mechas longas** (abaixo dos ombros na frente, em botas, cinto, sombras do manto).
   Uma cor da rampa fora do cabelo **não é** vazamento por si só: a roupa pode usar o mesmo tom
   escuro. É vazamento quando há:
   - **pixels cinza/prata ou azul vivo** dentro do cabelo (fora da rampa de referência). Troque
     pelo tom da rampa de **luminosidade mais próxima**;
   - **mecha solta sobre a roupa** com contorno quebrado (pixels de cabelo encostando direto na
     roupa sem o contorno #0D1117). Feche o contorno ou repinte a mecha com a cor da roupa ao
     redor, copiando o vizinho mais próximo da roupa;
   - **pixel de cabelo isolado** (1 bloco 2 × 2 sem vizinhos de cabelo). Repinte com a cor do
     vizinho majoritário. A ferramenta `clean_isolated_pixels` ajuda, mas use-a **apenas dentro de
     uma seleção** da área do cabelo, nunca no quadro todo.
3. **Coerência entre quadros.** Compare o quadro 0 das poses com os demais: o coque e a mecha longa
   devem ter **a mesma rampa** em todos. Se um quadro tiver o cabelo mais claro, mais azul ou mais
   cinza, repinte com a rampa de referência, tom por tom.
4. **Combate:**
   - `robe/hair_coque_longo_combat` não tem corrida nem dano próprios: **não invente** esses quadros
     (o jogo usa os das poses);
   - `armor/hair_coque_longo_combat`: confira em especial os quadros de golpe, onde o rastro
     branco-azulado da espada **não é cabelo**. Não mexa nele.
5. Salve como `base_*` e mostre ao usuário o **antes × depois** do busto e de 2 quadros.

#### B) Feminino Artista Marcial / Rabo de Cavalo: reflexos azulados

O rabo de cavalo tem reflexos **azul-saturados** (na peça de combate e na folha 4×4, sobretudo nos
quadros de corrida e golpe).

1. Delimite a região do rabo de cavalo com uma seleção retangular por quadro (cabeça + rabo; o rabo
   balança e muda de lugar a cada quadro).
2. Dentro da seleção, classifique cada pixel de cor fria:
   - **azul do cabelo** = saturação alta, matiz azul, dentro do volume do rabo, cercado por pixels
     de cabelo;
   - **não é cabelo** = rastro do golpe (arco branco-azulado longo e fino, fora do volume do rabo),
     roupa azul-ardósia (tabardo) ou detalhes de metal.
3. Troque **apenas o azul do cabelo** pelo tom da rampa preta de luminosidade equivalente:
   reflexo claro → `#3D3F4D`/`#5A6070`, azul médio → `#2B2A33`, azul escuro → `#1C1A1F`.
4. O tabardo azul-ardósia **é roupa**: antes de começar, meça a rampa dele com `get_pixels` no meio do
   peito, onde não há cabelo, e não toque nessas cores, mesmo quando encostam no rabo.
5. Confira a sequência inteira tocando os quadros em ordem: o rabo não pode piscar entre preto e
   azul.
6. Salve como `base_*` e mostre o antes × depois ao usuário.

#### C) Masculino Hanfu de Jade: montar a partir de dois modelos

Não existe arte masculina do Jade. Monte uma: **cabeça e pescoço** do Manto Imperial masculino
(`robe/hair_coque_longo_*`) sobre o **corpo** do Jade feminino (`jade/hair_meio_preso_*`).

1. **Escolha a fonte da cabeça por peça e por quadro:**
   - busto: `robe/hair_coque_longo_bust.png`;
   - poses e folha 4×4: o quadro **de mesma pose** do Manto (o quadro 0 com o 0, o quadro de corrida
     com o de corrida e assim por diante).
2. **Recorte a cabeça masculina** numa camada separada: do topo do coque até a base do pescoço,
   incluindo as mechas longas, **sem** gola nem ombro do manto.
3. **Remova a cabeça feminina** do corpo do Jade, na camada de baixo: cabelo, rosto e pescoço até a
   gola. Onde o cabelo feminino cobria a roupa (costas, ombros), **reconstrua a roupa** copiando a
   textura vizinha do próprio Jade (hanfu verde/creme), pixel a pixel, mantendo o contorno.
4. **Alinhe:** a base do pescoço masculino deve encaixar no centro da gola do Jade. Mova a camada em
   passos de **2 px** (bloco de arte) até a gola fechar sem buraco nem sobreposição.
5. **Proporção:** o corpo do Jade é mais estreito. Se os ombros parecerem pequenos para a cabeça, **não
   escale** (escalar estraga o pixel art). Em vez disso, alargue 1 bloco (2 px) de cada lado dos
   ombros repintando a borda do hanfu, com contorno.
6. **Mechas longas:** devem cair **por cima** do hanfu nas costas, com contorno #0D1117 entre cabelo
   e roupa.
7. **Pele:** o tom do pescoço masculino deve bater com o das mãos do Jade. Se divergir, ajuste o
   pescoço para a rampa de pele das mãos.
8. Faça primeiro **só o busto e o quadro 0 das poses** e mostre ao usuário. **Espere aprovação**
   antes de montar os demais quadros: é o item de maior risco do guia.
9. Combate: o Jade feminino tem combate só em `coque_longo` (`jade/hair_coque_longo_combat.png`).
   Para o Jade masculino, **não monte combate** nesta rodada.
10. Salve como `base_*` em `protagonist_v2/masculino/jade/`.

---

## 4. O que produzir

Para **cada modelo** (4 masculinos, já com o Jade montado, + 4 femininos = 8), a partir do `base_*`
da seção 3.3:

| | Preto | Marrom |
|---|---|---|
| **Olhos verdes** | ✔ | ✔ |
| **Olhos azuis** | ✔ | ✔ |
| **Olhos castanhos** | ✔ | ✔ |

São **6 variações por modelo**, cada uma em **todas as peças**: busto, poses, folha 4×4 e combate
(quando existir). Total: 8 modelos × 6 variações = **48 conjuntos**.

**Só mudam os pixels de íris e de cabelo.** Contorno, pele, roupa, espada e posição de cada pixel
ficam idênticos ao modelo.

### 4.1 Onde salvar (nunca sobrescreva os modelos)

```
core/ui/art/protagonist_v2/<genero>/<pasta_traje>/<cabelo>_<olhos>_<peca>.png
```

- `<genero>`: `masculino` | `feminino`
- `<pasta_traje>`: `martial` | `robe` | `armor` | `jade`
- `<cabelo>`: `preto` | `marrom`
- `<olhos>`: `verde` | `azul` | `castanho`
- `<peca>`: `bust` | `poses` | `4x4` | `combat` (copie o `.json` do combate ao lado, com o mesmo nome
  base; o conteúdo não muda)

Exemplo: `core/ui/art/protagonist_v2/feminino/armor/marrom_azul_bust.png`.

**Não** crie `.import` à mão: o Godot gera esses arquivos sozinho na próxima importação.

---

## 5. Paleta-alvo

Trabalhe por **rampas** (3 a 5 tons do escuro ao claro), não por cor única. Primeiro meça a rampa
real do modelo com `get_pixels` sobre a área do cabelo e dos olhos. Depois mapeie **tom por tom**,
preservando a ordem de luminosidade: o pixel mais escuro do original vira o mais escuro da rampa
nova.

### Cabelo

| Variação | Rampa sugerida (escuro → claro) | Observação |
|---|---|---|
| **Preto** | `#0D0C10` · `#1C1A1F` · `#2B2A33` · `#3D3F4D` · (brilho) `#5A6070` | neutro, levemente frio; **sem azul saturado** |
| **Marrom** | `#1E120B` · `#3A2414` · `#5C3821` · `#7A4E2E` · (brilho) `#9C6B43` | confira com o tom do `jade/hair_coque_longo_bust.png` |

O contorno externo do cabelo continua `#0D1117` (o contorno geral). Não pinte o contorno.

### Olhos (íris)

As cores-base são as da tabela `EYE_COLORS` do jogo:

| Variação | Base | Rampa sugerida (sombra → base → brilho) |
|---|---|---|
| **Verde** | `#339E4D` | `#1B5A2B` · `#339E4D` · `#6CCB7F` |
| **Azul** | `#3875E0` | `#1D3F80` · `#3875E0` · `#7FA8F0` |
| **Castanho** | `#73451F` | `#3E2410` · `#73451F` · `#A06A3A` |

O ponto de brilho branco do olho (1 pixel de arte) **fica branco**. A pupila e o contorno do olho
**ficam como estão**.

---

## 6. Como trabalhar no Pixelorama (MCP)

### 6.1 Cuidados com o ambiente (aprendidos na prática)

1. **O Pixelorama roda em Flatpak.** O `/tmp` dele é isolado do sistema. Para abrir e exportar,
   **use sempre caminhos absolutos sob `/home/pedro/`** (por exemplo, o próprio repositório). Um
   `export_image` para `/tmp` diz "sucesso", mas o arquivo nunca aparece.
2. **Uma chamada por vez.** O servidor não enfileira: chamadas disparadas juntas executam fora de
   ordem (já aconteceu de exportar antes de desenhar). Espere a resposta de cada ferramenta antes
   de mandar a próxima.
3. **Confira o arquivo exportado do lado de fora.** Leia o PNG gerado (abra a imagem) antes de dar a
   etapa por concluída.
4. **Exporte em escala 1** (`scale: 1`). Os arquivos já estão no tamanho final; a ampliação ×2 já
   está nos pixels.
5. A ponte precisa do Pixelorama **aberto**. Para conferir, rode
   `curl http://127.0.0.1:7373/health`.

### 6.2 Fluxo recomendado por modelo

1. **Abra o modelo** (`open_project`/importação do PNG) a partir do caminho absoluto no repositório.
2. **Duplique para trabalhar:** nunca edite o arquivo original. Trabalhe numa cópia ou salve o
   projeto `.pxo` numa pasta de trabalho, por exemplo `/home/pedro/Workspace/Aeons/tools/pixelorama_work/`.
3. **Mapeie a paleta:**
   - leia os pixels do cabelo e dos olhos com `get_pixels` e liste as cores distintas;
   - separe as que pertencem **só** ao cabelo e **só** à íris. Atenção: tons escuros do cabelo
     podem coincidir com sombra de roupa ou contorno;
   - desconfie de qualquer cor que também aparece fora da cabeça.
4. **Troque por região, não globalmente.**
   - Para o cabelo: selecione a área (`select_rect` ou equivalente) e troque cor por cor dentro da
     seleção. Uma troca global no quadro inteiro pinta botas, cinto e sombras de roupa que usem o
     mesmo tom. **Esse é exatamente o vazamento que estamos eliminando.**
   - Para os olhos: a íris tem poucos pixels (busto: cerca de 2 a 6 por olho; sprite: 1 bloco 2 × 2
     ou nenhum visível). Pinte pixel a pixel com `draw_pixels`.
5. **Faça a variação de cabelo primeiro** (preto e marrom), salve as duas bases e só então
   multiplique pelos 3 olhos. São 2 trocas de cabelo e 6 trocas de olho, em vez de 6 de cada.
6. **Repita em todos os quadros:** poses (7), folha 4×4 (16) e combate (todos os quadros do `.json`).
   As posições mudam de quadro para quadro; não copie coordenadas de um quadro para outro sem
   conferir.
7. **Exporte** (`export_image`, `scale: 1`) com o nome da seção 4.1 e confira o PNG.

### 6.3 Ordem sugerida

0. **Correções prévias (seção 3.3):** A (masculinos) → B (rabo do Marcial) → C (Jade masculino,
   com aprovação no meio). Cada uma termina com o antes × depois mostrado ao usuário.
1. **Feminino / Armadura de Batalha / Trança.** Cabelo escuro bem separado da armadura cinza, bom
   para calibrar o processo das variações.
2. Mostre ao usuário o resultado: **busto + quadro 0 das poses**, nas 6 variações lado a lado.
   **Espere aprovação.**
3. Os outros femininos e depois os masculinos.
4. O combate por último (é o arquivo mais longo).

---

## 7. O que NÃO fazer

- **Não gere arte nova por IA** e não redesenhe personagem, pose ou roupa. Só troque cores de cabelo
  e íris.
- **Não sobrescreva** nada em `core/ui/art/protagonist/` (modelos atuais, máscaras `*_hairmask.png`,
  `.import`). A saída vai para `core/ui/art/protagonist_v2/`.
- **Não use** troca de cor global no quadro inteiro, preenchimento com tolerância alta, filtros,
  suavização, anti-aliasing, redimensionamento com interpolação nem ajuste de matiz/saturação na
  imagem inteira.
- **Não mexa** em contorno, pele, roupa, espada nem no brilho branco do olho.
- **Não mude** tamanho de tela, posição da figura, linha dos pés (y = 244) nem ordem dos quadros: os
  scripts e o jogo leem por posição.
- **Não crie** pixels semi-transparentes. O alfa é 0 ou 255.
- **Não rode** os testes do Godot (`tests/run_tests.sh`, `TestRunner.tscn`, `--quit-after` ou
  equivalentes) sem autorização explícita do usuário. É regra do projeto (`AGENTS.md`).
- **Não altere código** (`AvatarOptions.gd`, `ProtagonistSelect.gd`, shaders). Ligar as variações
  `protagonist_v2` ao jogo é uma etapa separada: quando a arte estiver aprovada, avise o usuário.
  Com cor assada, o `HairTint` deve ser desligado para esses arquivos.
- **Não faça commit nem push** sem o usuário pedir. A branch de trabalho atual é
  `feat/perfis-protagonista-limpos`.
- **Não use `/tmp`** para arquivos que precisam ser lidos depois (ver 6.1).

---

## 8. Conferência de cada conjunto

- [ ] Mesmo tamanho do modelo (192², 1792×256, 1024², combate igual) e figura na mesma posição.
- [ ] Diferença em relação ao modelo **só** em pixels de cabelo e íris. Para conferir, compare os
      dois PNGs pixel a pixel e veja se as diferenças ficam só na cabeça.
- [ ] Cabelo preto sem azul saturado; cabelo marrom sem tom alaranjado ou ruivo.
- [ ] Olhos legíveis no busto; nos sprites, cor visível onde o olho aparece.
- [ ] Nenhum pixel de cabelo novo sobre roupa ou pele; nenhum pixel de cabelo antigo esquecido.
- [ ] Nome e pasta conforme a seção 4.1; `.json` do combate copiado.
- [ ] Nada sobrescrito em `core/ui/art/protagonist/`.
