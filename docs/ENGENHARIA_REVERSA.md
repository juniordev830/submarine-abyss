# Engenharia reversa e estudo — Submarine Abyss

## Objetivo e fluxo

Exploração submarina com oxigênio, sonar e coleta. ocean.gd organiza mundo e HUD. submarine.gd aplica movimento, e oxygen_rules.gd separa consumo, reposição, profundidade e busca de alvos.

**Tecnologias identificadas** · GDScript, Python, Godot.

**Revisão de referência** · `f73792ac6923`.

## Mapa do código

| Caminho | Papel de leitura | Símbolos selecionados |
| --- | --- | --- |
| [core.py](../core.py) | Implementação | `finite`, `Point`, `Point.__post_init__`, `Mission`, `Mission.reset`, `Mission.move`, `Mission.tick`, `Mission.collect`, `Mission.deliver` |
| [scripts/ocean.gd](../scripts/ocean.gd) | Implementação | `_ready`, `_setup_environment`, `_create_world`, `_add_visual`, `_create_collectibles`, `_unhandled_key_input`, `_process`, `_finish_mission`, `_refresh_hud`, `_setup_sonar_input` |
| [scripts/oxygen_rules.gd](../scripts/oxygen_rules.gd) | Implementação | `consume_oxygen`, `replenish_oxygen`, `can_collect`, `oxygen_rate_at_depth`, `estimated_oxygen_seconds`, `nearest_target_index`, `sonar_direction`, `sonar_relative_direction` |
| [scripts/submarine.gd](../scripts/submarine.gd) | Implementação | `_ready`, `_part`, `_physics_process` |
| [scenes/main.tscn](../scenes/main.tscn) | Cena Godot versionada | — |

## Configuração e referências

Ambiente e dependências: [project.godot](../project.godot).

## Roteiro de estudo e desenvolvimento

1. Comece pelo fluxo descrito acima e localize seus pontos de entrada no mapa. Acompanhe uma entrada válida até a transformação ou a resposta.
2. Abra um teste relacionado ao fluxo e descreva qual regra ele protege. Compare o tratamento esperado para entradas válidas, inválidas e nos limites.
3. Ao adicionar uma regra, determine qual módulo controla o dado e cubra o caso nesse nível. Em seguida, confira o efeito no comando, na API ou na interface de entrada.

**Pergunta de entrevista**

Que caso de borda distingue falta de oxigênio de coleta fora do alcance?

## Testes versionados

Arquivos para começar a leitura dos cenários de teste: [tests/test_core.py](../tests/test_core.py), [tests/test_oxygen.gd](../tests/test_oxygen.gd), [tests/test_scene_restart.gd](../tests/test_scene_restart.gd), [tests/test_package.py](../tests/test_package.py).

Os comandos e versões de runtime usados no CI ficam em [.github/workflows/ci.yml](../.github/workflows/ci.yml), [.github/workflows/godot-exploration.yml](../.github/workflows/godot-exploration.yml).

[Voltar ao README](../README.md).
