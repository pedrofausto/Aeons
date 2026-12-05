# Fichas de Personagens-Chave do Ato I (Parte 2 de 2) — Líderes Populares, Timeline Dialogic 2 e Hooks de Estado

> **Nota de uso no Antigravity:** Esta Parte 2 continua `fichas_personagens_ato1_parte1_vozes.md`, trazendo as fichas de **Mestra Lin** e **Mestre Shen**, a *timeline* de referência do interlúdio da chuva em Nanlu, o mapeamento de variáveis com `WorldState.gd` / `EssenceState.gd` e as regras de blindagem narrativa para *vibecoding*.
> **Nota de cânone do repositório:** No projeto atual, o interlúdio de Linhai já existe em `eras/act_01_tianxu/interludes/celeiros_de_linhai.dtl` (com a velha Qiu), os scripts usam `WorldState.alignment`, `WorldState.popular_support`, `WorldState.doctrine` e `EssenceState.philosophical_echoes`, e a pasta da era é `eras/act_01_tianxu/`.

---

## Fichas Individuais (Personagens 4 e 5)

### 4. Mestra Lin (Lótus de Cinza)
- **ID Dialogic:** `mestra_lin`
- **Facção:** Irmandade do Lótus de Cinza
- **Classe:** *Daoshi* / Xamã *Wu*
- **Base:** Templo do Bambu Cinzento

**Perfil e Arco:**  
Antiga curandeira de aldeia que uniu camponeses famintos sob talismãs taoístas e ritos populares inspirados nos Turbantes Amarelos. Começa como aliada indispensável do protagonista em Nanlu, curando tropas e levantando o povo contra os coletores imperiais.

**A Fratura Moral:**  
À medida que o exército cresce, parte de seus discípulos radicais passa a queimar armazéns de famílias nobres inteiras e exigir purificação pelo fogo. Mestra Lin oscila entre a compaixão taoísta e a fúria milenarista.

> *"Quando o Céu antigo fica surdo ao choro das colheitas, não somos nós que quebramos a harmonia — é a própria terra que cospe os seus senhores."*

- **Regra de Voz (para Vibecoding):** Alterna imagens calmas da natureza (água, cinza, raiz, estação) com profecias cortantes. Nunca usa termos militares formais; chama esquadrões de "correntes" e batalhas de "podas".
- **Dilema da Doutrina:** Na metade do Ato I, ela pede apoio para incendiar a prefeitura de Dongwan. Acompanhar o plano acelera a **Linha Revolucionária** e derruba o Apoio Popular urbano; impedi-la na **Linha Pacifista** força um duelo de convicção para salvar a aliança.

---

### 5. Mestre Shen (O Andarilho Moísta)
- **ID Dialogic:** `mestre_shen`
- **Facção:** Liga dos *Youxia* e Moístas
- **Classe:** *Youxia* / Estrategista *Junshi*
- **Base:** Nômade (Nanlu & Dongwan)

**Perfil e Arco:**  
Veterano errante herdeiro da ética de *Youxia* e engenharia defensiva moísta: só aceita lutar para defender o fraco e recusa qualquer cargo na corte. Ele não aparece no mapa como conquistador — surge nos interlúdios noturnos para testar o caráter do jogador.

**Conexão Filosófica:**  
Verbaliza o fio filosófico central (*"Se você só sabe trocar o nome do carcereiro, a cela continua intacta"*). Só se junta como unidade de elite se Alinhamento e Apoio Popular estiverem altos.

> *"Qualquer general medíocre sabe tomar uma muralha. Quero ver o que você faz na manhã seguinte, quando a cidade tomada não tiver mais inimigos para você culpar."*

- **Regra de Voz (para Vibecoding):** Tom sereno, ligeiramente irônico, cheio de perguntas incômodas. Evita misticismo obscuro e legalismo frio — prefere exemplos concretos do cotidiano de ferreiros, barqueiros e mães de soldados.
- **Dilema de Recrutamento:** Se o jogador cometer um único massacre (como romper os diques de Hanmen ou saquear Linhai), Mestre Shen abandona a campanha definitivamente — deixando apenas uma carta crítica.

---

## Cena de Referência para o Dialogic 2: O Interlúdio da Chuva em Nanlu

*(Adaptar paths para `res://eras/act_01_tianxu/...` e variáveis para `WorldState.alignment`, `WorldState.popular_support`, `WorldState.doctrine` / `Dialogic.signal_event` ao integrar como cena nova.)*

```text
[background arg="res://eras/act_01_tianxu/art/environments/bg_linhai_canals.png" fade="0.8"]
join protagonist_act1 (troubled) left
join mestre_shen (watchful) right
join mestra_lin (serene) center

mestra_lin: Os celeiros de Linhai ainda têm arroz trancado sob o selo do Chanceler.
mestra_lin: Enquanto nossos pelotões marcham com fome, os oficiais da Regência dormem secos atrás do portão.
mestre_shen (wry): E se abrirmos os celeiros à força esta noite, Mestra Lin? Quem paga o troco quando os guardas voltarem amanhã?
mestra_lin (fervent): Quem já morre de fome hoje não teme o amanhã, andarilho. O Céu antigo já caiu.

protagonist_act1 (troubled): Os camponeses da aldeia baixa estão olhando para as nossas bandeiras. O que fazemos com o estoque apreendido?

- Distribuir todo o arroz às aldeias e marchar com ração curta. (Honra / Pacifista)
	protagonist_act1 (resolute): Abram os portões para os civis primeiro. Meus soldados aguentam mais um dia de marcha seca.
	mestre_shen (approval): Curioso. Um comandante que escolhe passar fome antes da cidade que tomou. Talvez valha a pena caminhar com você.
	mestra_lin (serene): Que a água lave a ferida... mas não espere que o Chanceler tenha a mesma piedade.

- Dividir metade para o exército e prender os oficiais locais em silêncio. (Equilíbrio Tático)
	protagonist_act1 (neutral): Metade para os famintos, metade para a guarnição. Sem saques, sem execuções.
	mestre_shen (watchful): Prudente. Só tome cuidado para que a conta justa não vire desculpa amanhã.

- Confiscar tudo para o exército e incendiar o posto fiscal. (Revolucionário / Sombrio)
	protagonist_act1 (hardened): Quem não segura a alabarda não segura a fronteira. O estoque vai para a vanguarda — e queimem o selo imperial.
	mestra_lin (fervent): Assim seja! Que a fumaça avise Tiandu que a paciência acabou.
	mestre_shen (grave): Você acabou de trocar um carcereiro por um incêndio, rapaz. Lembre-se disso quando o fogo pedir mais lenha.

leave --All--
```

---

## Ponte entre Dialogic 2, `WorldState.gd` e `EssenceState.gd`

| Conceito no Roteiro | Destino Canônico no Godot 4 (`SCHEMA_CANON.md`) | Visível ao Jogador? |
|---|---|---|
| Alinhamento | `WorldState.alignment` (`0..100`) | Sim |
| Apoio Popular | `WorldState.popular_support` (`0..100`) | Sim |
| Doutrina | `WorldState.doctrine` (`-100..+100`) | Indireto |
| Ecos Filosóficos | `EssenceState.philosophical_echoes` / `aeon_resistance_flags` | **Não (100% secreto nos Atos I–IV)** |

---

## Regra de Ouro para Vibecoding de Vozes

> *"Quando usar um LLM para gerar novas falas do Ato I, passe apenas a ficha do personagem e o `STATE_LEDGER.md` da província atual — nunca o arquivo da cosmologia dos Aeons."*
