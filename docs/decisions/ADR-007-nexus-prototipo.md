# ADR-007 — Decisões do protótipo do NEXUS (Fase 2)

- Data: 02/12/2026
- Estado: **Aceito** — decidido pelo Claude com a autonomia concedida pelo Franco em 02/12/2026

## Decisões
| Tema | Decisão | Motivo |
|---|---|---|
| Rolos | 3 rolos, 1 linha | Clareza para o jogador e balanceamento simples |
| Garantia | Raro ou melhor em no máximo 10 giros (medidor de 100; nada +15, comum/incomum +10; Raro+ zera) | Progressão garantida (pilar 5) |
| Escolha do resultado garantido | Peso pela chance natural, com combinações **ainda não descobertas ×4** (exceto lendárias) | Pilar da descoberta; a simulação mostrou campanhas presas sem isso |
| Marcos do Códice | 6 descobertas → decifra o Olho; 8 → carga lendária; 11 → carga lendária + 5 cristais | Lendária alcançável por progresso, nunca só por sorte |
| Padrões | Símbolo exato, categoria, "qualquer" e **variáveis de categoria** (`$a`: mesma categoria) | Sem variáveis, 86% dos giros davam "nada" |
| Variáveis em Raro+ | Proibidas (validador) | A garantia monta o resultado posição a posição |
| Energia | O NEXUS nunca dá energia (validador + teste) | Energia só vem de jogar (doc 04) |
| Glifos | Formas geométricas desenhadas por código; não decifrado = anel tracejado | Sem risco de propriedade intelectual; arte final na Fase 6 |
| Nomes e lore | Provisórios e originais, revisáveis pelo Franco | Narrativa final é construída em conjunto |
| Gerador aleatório | Estado salvo como texto | JSON perderia precisão em inteiro de 64 bits |
| Recursos iniciais (protótipo) | 10 energia, 2 cristais por campanha nova + botão "+10 energia" só em build de teste | Energia real virá de missões (Fases 4–6) |

## Resultado medido (simulação de 100 mil giros, `docs/perf/nexus-sim-primordial.md`)
- Natural: nada 62,4% · comum 29,5% · incomum 5,9% · raro 2,1% · lendário 0,15%
- Com garantia: Raro 12,3% · Lendário 0,95% dos giros; maior sequência sem Raro = 9
- Calculado × observado: desvio máximo z = 1,77
- 300 campanhas: 1ª lendária em média no giro 48 (pior: 132) ≈ 11 missões
