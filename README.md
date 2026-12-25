# Submarine Abyss

**Navegação** · [Jogo em Godot](#jogo-em-godot) · [Núcleo Python e planejamento](#núcleo-python-e-planejamento) · [Código e estudo](docs/ENGENHARIA_REVERSA.md)

## Jogo em Godot

**Status:** versão 0.1.0 experimental local, MVP inicial de exploração submarina 3D em Godot 4.2+ (GDScript).

### Jogabilidade
- Controle um submarino 3D em um cenário subaquático geométrico com rochas, corais, neblina e iluminação azul.
- Explore a região para encontrar **cinco pérolas luminosas**.
- O oxigênio diminui com o tempo; cada pérola recupera uma parte do oxigênio.
- Vence ao encontrar cinco pérolas antes de o oxigênio acabar. Se o oxigênio chegar a zero no mesmo quadro de uma coleta, a expedição termina sem coletar a pérola. Após vitória ou derrota, a movimentação do jogador fica desativada até reiniciar.

### Controles
- **W/S ou setas para cima/baixo:** avançar e recuar.
- **A/D ou setas esquerda/direita:** girar.
- **Q/E:** descer/subir.
- **R:** reiniciar expedição (um toque; segurar não reinicia continuamente).

### Rodar
Instale Godot 4.2+ (edição padrão), abra `project.godot` e pressione **F5**.

### Testar regras
```bash
godot --headless --path . --script tests/test_oxygen.gd
godot --headless --path . --script tests/test_scene_start.gd
godot --headless --path . --script tests/test_scene_outcome.gd
godot --headless --path . --script tests/test_scene_restart.gd
```

A CI verifica que um checkout limpo inicia a cena com a câmera, o painel da expedição e o contador de oxigênio em execução, sem abrir o editor. Também verifica o reinício real da cena mediante evento de teclado, repetição da tecla, reposição do estado e HUD final. Em Godot 4.3, o renderer dummy em modo headless emite diagnósticos `mesh_get_surface_count` no descarte das malhas, já presentes antes desta versão; as verificações encerram com sucesso. Godot 4.8 headless executa os mesmos testes sem esses diagnósticos. O teste headless não é uma validação gráfica.

### Estrutura
- `scripts/submarine.gd`: controles e representação 3D do submarino.
- `scripts/ocean.gd`: geração do ambiente, pérolas e interface.
- `scripts/oxygen_rules.gd`: regras puras de oxigênio e coleta.
- `tests/test_oxygen.gd`: testes de regras.

### Mapa de arquitetura

```mermaid
flowchart TD
  subgraph entrada["Entrada do jogo"]
    Projeto("Projeto<br/>project.godot")
    Cena("Cena principal<br/>scenes/main.tscn")
  end
  subgraph jogo["Simulação 3D"]
    Oceano("Mundo, missão e HUD<br/>scripts/ocean.gd")
    Submarino("Movimento e modelo 3D<br/>scripts/submarine.gd")
    Oxigenio("Oxigênio e sonar<br/>scripts/oxygen_rules.gd")
  end
  subgraph python["Modelo independente"]
    Missao("Missão com energia e oxigênio<br/>core.py")
    Testes("Testes do modelo<br/>tests/test_core.py")
  end
  Projeto -->|inicia| Cena
  Cena -->|carrega| Oceano
  Oceano -->|cria e encerra controle| Submarino
  Oceano -->|reinicia com R sem repetição| Cena
  Oceano -->|calcula consumo e direção| Oxigenio
  Testes -->|exercitam| Missao
  classDef launch fill:#daeafb,stroke:#44698e,color:#10263b
  classDef runtime fill:#d8eee8,stroke:#3d7768,color:#102e28
  classDef model fill:#f4e7d4,stroke:#886c43,color:#382b17
  class Projeto,Cena launch
  class Oceano,Submarino,Oxigenio runtime
  class Missao,Testes model
  style entrada fill:#e4e8fb,stroke:#9b8cba,color:#232642
  style jogo fill:#def0e8,stroke:#3d7768,color:#102e28
  style python fill:#f4e7d4,stroke:#886c43,color:#382b17
  linkStyle default stroke:#51466e,stroke-width:2px
```

A [cena principal](scenes/main.tscn) usa o [controlador do oceano](scripts/ocean.gd), que instancia o [submarino](scripts/submarine.gd) e consulta as [regras de oxigênio e sonar](scripts/oxygen_rules.gd). O [modelo Python](core.py) tem [testes próprios](tests/test_core.py) e não é importado pelo Godot.

### Pacote local de fontes

A versão 0.1.0 contém somente código, cenas geométricas, documentação e testes sob a [licença MIT do projeto](LICENSE). O motor Godot é instalado separadamente; o ZIP não inclui binários, áudio, texturas externas, configurações pessoais ou arquivos gerados.

```bash
python tools/build_source_release.py submarine-abyss-0.1.0.zip
python -m zipfile -t submarine-abyss-0.1.0.zip
```

O teste Python cria dois ZIPs idênticos no mesmo ambiente, verifica a integridade, impede sobrescrita e executa a demonstração extraída. Para testar o jogo extraído, abra seu `project.godot` ou execute a suíte Godot acima. Para retornar a uma revisão anterior, restaure o respectivo pacote de fontes validado; não há dados persistentes nem migrações. Consulte [CHANGELOG](CHANGELOG.md). A exportação de um executável para distribuição com o motor, a validação gráfica e de desempenho em hardware real e o fluxo completo da missão com entrega na base ainda não foram concluídos.

### Limites
Protótipo de formas geométricas, sem biomas, inimigos, narrativas, áudio, efeitos avançados de água nem salvamento. É um jogo experimental, não uma simulação de mergulho real.


### Consumo variável de oxigênio (novo)

A quantidade de oxigênio consumida por segundo agora depende da profundidade **simulada**. Quanto mais baixo o submarino estiver no cenário, maior será a taxa: o valor base é **1,5 unidade/s**, aumentando gradualmente até o dobro em profundidades maiores. O HUD exibe a profundidade do jogo e uma estimativa dos segundos restantes se a taxa atual permanecer constante.

O cálculo está isolado em `scripts/oxygen_rules.gd` e é verificado por novos testes em `tests/test_oxygen.gd`. A estimativa não prevê movimentos futuros, reposição por pérolas nem mudanças de profundidade.

**Atenção:** as regras são de um jogo e não representam consumo de ar, limites ou procedimentos seguros de mergulho reais.

### Sonar de localização

Pressione **Espaço** durante a expedição para ativar o sonar por **3 segundos**. O HUD mostra a direção cardeal (ou `SUBIR`/`DESCER`) e a distância até a pérola mais próxima ainda não coletada. A recarga é de **8 segundos** e começa na ativação. O alvo é recalculado enquanto o sonar estiver ativo; assim, ao coletar uma pérola, a próxima é indicada automaticamente.

O sonar é uma ajuda de navegação baseada nas coordenadas do jogo, sem representar um equipamento real. As regras de seleção, distância e direção são cobertas em `tests/test_oxygen.gd`.

#### Orientação relativa e alerta de oxigênio

O sonar agora mostra também a posição da pérola **em relação à frente do submarino**: `FRENTE`, `ATRAS`, `DIREITA`, `ESQUERDA`, `SUBIR` ou `DESCER`. A direção absoluta permanece no HUD para orientação adicional. Quando o oxigênio chega a **20% ou menos**, aparece um aviso enquanto a missão estiver ativa.

Foram acrescentados testes para a orientação e para evitar valores numéricos inválidos nas regras de oxigênio.

## Núcleo Python e planejamento

### Vertical slice

Uma pequena região submersa com submarino controlável, medidor de energia e oxigênio fictícios, ponto de coleta e retorno à base. Objetivo: completar uma missão simples sem esgotar os recursos.

### Regras para desenvolver

- Profundidade, posição e energia têm limites bem definidos.
- Movimento vertical deve respeitar superfície e fundo da região.
- Uma coleta pode acontecer apenas quando o submarino estiver no alcance.
- Energia não pode se tornar negativa nem ser gasta duas vezes em um único evento.
- Missão passa de pendente para concluída ao entregar o item na base.

### Critérios de aceitação

1. O submarino se move nos três eixos com controle previsível.
2. A interface mostra profundidade e recursos atuais.
3. Coletar fora do alcance não produz item.
4. Retornar à base após a coleta encerra a missão.
5. É possível reiniciar o cenário e repetir resultado com configurações iguais.

### Etapas

- [ ] Definir engine, coordenadas e câmera subaquática.
- [ ] Criar domínio com testes de limites de profundidade e recursos.
- [ ] Montar cenário pequeno de teste, com assets licenciados.
- [ ] Adicionar interação e objetivo único.
- [ ] Medir desempenho em hardware de referência e registrar comandos.

Não prometer comportamento realista de pressão oceânica ou segurança de navegação.

### Testes do núcleo Python

Exploração em três eixos com limites de profundidade, energia, oxigênio, coleta e entrega de missão.

O núcleo Python também impede movimentos, coletas e entregas após esgotar o oxigênio, e não aceita repetir uma entrega concluída; reiniciar restaura a missão.

O arquivo `core.py` contém a implementação executável em Python 3.11+ e `tests/test_core.py` cobre regras, entradas inválidas e repetibilidade. O núcleo Python roda de forma independente da versão visual.

Para executar a demonstração:

```bash
python core.py
```

Para verificar o comportamento:

```bash
python -m unittest discover -s tests -p 'test_*.py' -v
```

O GitHub Actions executa a suíte em cada PR. A lista de tarefas do roteiro acima descreve o objetivo completo do jogo e não deve ser interpretada como pronto para publicação.

## Código e roteiro de estudo

Que caso de borda distingue falta de oxigênio de coleta fora do alcance? O [guia de engenharia reversa](docs/ENGENHARIA_REVERSA.md) reúne o mapa dos módulos e uma pergunta técnica baseada no projeto.

Mantido por [João Junior](https://github.com/juniordev830).
