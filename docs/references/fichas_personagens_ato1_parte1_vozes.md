# Fichas de Personagens-Chave do Ato I (Parte 1 de 2) — Matriz Dialogic 2 e Núcleo Político-Militar

> **Nota de uso no Antigravity:** Esta Parte 1 contém a matriz técnica de personagens (`.dch`) para o Dialogic 2 e as fichas completas de **Han Yan**, **Chanceler Gao Shen** e **General Wei Bo**. A **Parte 2** (`fichas_personagens_ato1_parte2_dialogic2.md`) traz **Mestra Lin**, **Mestre Shen**, a *timeline* pronta do interlúdio da chuva e o mapeamento de variáveis com `WorldState.gd` e `EssenceState.gd`.
> **Nota de cânone do repositório:** No código atual, a pasta da era é `eras/act_01_tianxu/`, o nome padrão do protagonista na criação é `Shen Yue` (editável pelo jogador), e os singletons usam `WorldState.alignment`, `WorldState.popular_support`, `WorldState.doctrine` e `EssenceState.philosophical_echoes` / `aeon_resistance_flags`.

---

## Visão Geral Narrativa e Configuração no Dialogic 2

Para que os diálogos escritos via *vibecoding* não soem genéricos, cada personagem do Ato I precisa defender uma **visão coerente de mundo**:
- **Chanceler Gao Shen** acredita genuinamente que só a lei implacável impede a fome.
- **General Wei Bo** acha que apenas a espada garante respeito e ordem prática.
- **Mestra Lin** vê a insurreição espiritual como única cura para um império podre.
- **Mestre Shen** sabe que a liberdade só dura quando o povo aprende a não depender de salvadores.

Tecnicamente, no Dialogic 2 (Godot 4), cada ficha corresponde a um arquivo de personagem (`.dch`) com retratos nomeados por emoção, *Sound Moods* exclusivos para o som das letras e variáveis ligadas diretamente ao `WorldState.gd` e ao registro oculto `EssenceState.gd`.

---

## Matriz Técnica para o Dialogic 2 (`.dch`, Retratos e Ritmo de Voz)

| Personagem (`.dch`) | Papel / Facção | Retratos Obrigatórios | Cor do Nome & Som de Voz | Cadência de Fala | Eixo que Mais Pressiona |
|---|---|---|---|---|---|
| `protagonist_act1` | Comandante · Fronteira | `neutral`, `resolute`, `troubled`, `hardened` | Âmbar claro · Som seco e curto (bambu/madeira grave) | Frases concisas, observadoras; faz perguntas antes de julgar. | Todos (Alinhamento, Apoio Popular e Doutrina) |
| `gao_shen` | Chanceler · Regência | `calm`, `cold_smile`, `verdict`, `cracked` | Carmim escuro · Som pausado, quase metálico (selo de pedra) | Sentenças simétricas e legalistas; nunca levanta a voz. | Alinhamento & Ordem vs. Liberdade |
| `wei_bo` | General · Três Rios | `stern`, `battle_grin`, `furious`, `wounded` | Bronze oxidado · Som grave e rápido (percussão curta) | Direto, impaciente, repleto de metáforas de aço, cerco e tributo. | Doutrina Revolucionária / Pragmatismo |
| `mestra_lin` | Líder · Lótus de Cinza | `serene`, `fervent`, `grief`, `ominous` | Cinza-ouro · Som suave, ressonante (corda abafada) | Aforismos taoístas misturados a urgência camponesa. | Apoio Popular & Ruptura Social |
| `mestre_shen` | Estrategista · Liga Youxia | `watchful`, `wry`, `grave`, `approval` | Jade escuro · Som calmo e cadenciado | Irônico, socrático; testa a intenção por trás de cada vitória. | Alto Alinhamento & Fio Filosófico |

---

## Fichas Individuais (Personagens 1 a 3)

### 1. Han Yan (O Comandante Sem Linhagem)
- **ID Dialogic:** `protagonist_act1`
- **Classe Inicial:** *Fubing* / Oficial de Fronteira
- **Evolução:** *Youxia* (Bem) ou Senhor *Buqu* (Mal)
- **Local de Origem:** Vales de Nanlu

**Perfil e Arco:**  
Filho de um cartógrafo morto por atraso de impostos, Han Yan começa comandando uma guarnição esquecida nos canais de Nanlu. Não possui sangue nobre nem ambição imperial: luta inicialmente apenas para impedir que as aldeias vizinhas morram de fome entre os impostos da Regência e os saques das milícias.

**Semente Secreta (sigilo nos Atos I–IV):**  
Tem uma compulsão silenciosa por desenhar mapas de cor e sente uma estranha vertigem diante de céus noturnos perfeitamente parados. Quando derrotar o Chanceler em Tiandu, sua recusa em se ajoelhar diante da nova ordem precipita o encerramento forçado do primeiro ato.

> *"Não me importa quem assina o decreto em Tiandu. Se o arroz apodrece no celeiro enquanto o canal seca, o selo imperial não passa de ferro frio."*

- **Regra de Voz (para Vibecoding):** Nunca faz discursos grandiloquentes no início do ato. Fala de peso de mochilas, diques, arroz, pontes e nomes de soldados mortos. Só ganha tom filosófico nas falas finais, quando percebe que o império inteiro obedece a uma simetria cruel.
- **Dilema Central:** Para salvar os Vales de Nanlu rápido, ele aceita se tornar igual aos senhores da guerra que combate — ou paga o preço em tempo e sangue para vencer sem destruir quem jurou proteger?

---

### 2. Chanceler Gao Shen
- **ID Dialogic:** `gao_shen`
- **Facção:** Regência do Selo de Ferro
- **Classe Especial:** Magistrado Legalista / Estrategista Sombrio
- **Base:** Capital Tiandu

**Perfil e Arco:**  
Tutor do Imperador-Menino e arquiteto do Estado legalista de Tianxu. Gao Shen não é sádico nem corrupto por ganância pessoal: ele vive com austeridade monástica e acredita que a natureza humana é egoísta e caótica. Para ele, compaixão sem punição automática apenas multiplica guerras civis.

**Função na Trama:**  
É o rosto humano da lógica de contenção implacável dentro do Ato I. Ao longo do ato, tenta cooptar o protagonista caso o jogador demonstre eficiência brutal (Baixo Alinhamento).

> *"Um rio sem diques não é livre, jovem comandante. É apenas lama. Vocês chamam minha lei de prisão porque ainda não viram o que cresce fora dela."*

- **Regra de Voz (para Vibecoding):** Vocabulário administrativo, frio e preciso: usa palavras como *medida, balança, registro, desvio, contenção*. Trata rebeldes não como inimigos épicos, mas como "erros de cálculo" a serem corrigidos.
- **Dilema de Encontro:** Antes do cerco a Tiandu, Gao Shen oferece anistia total ao protagonista e entrega o general rival Wei Bo de bandeja — exigindo apenas que o jogador execute os líderes camponeses do Lótus de Cinza.

---

### 3. General Wei Bo
- **ID Dialogic:** `wei_bo`
- **Facção:** Feudo dos Três Rios
- **Classe:** Duelista Pesado / Catafractário
- **Base:** Portão de Hanmen

**Perfil e Arco:**  
Veterano das guerras da estepe norte que fechou o Desfiladeiro de Hanmen para cobrar tributo próprio quando a corte parou de pagar o soldo de suas tropas. Despreza tanto os burocratas de Tiandu quanto os místicos descalços do sul. Respeita apenas cicatrizes, logística e força cumprida.

**Volatilidade Política:**  
É o principal antagonista do meio do Ato I na rota honrada, mas pode se tornar um aliado mercenário temível se o jogador tiver poder bélico alto e aceitar suas condições duras.

> *"O Chanceler escreve ordens com tinta de pinheiro; eu as seguro com ferro congelado no passo da montanha. Se quer passar por Hanmen, pague em prata ou em ossos."*

- **Regra de Voz (para Vibecoding):** Fala curta, áspera e prática. Ri pouco e de forma seca. Costuma medir pessoas pelo número de homens que conseguem alimentar e pelo terreno que conseguem segurar sob chuva ou neve.
- **Dilema da Barragem:** Ao cercar Hanmen, Wei Bo desafia o jogador: enfrentar sua guarnição de frente em terreno desfavorável (honra) ou aceitar o plano de um engenheiro desertor para romper os diques do rio — afogando o forte e duas aldeias civis.
