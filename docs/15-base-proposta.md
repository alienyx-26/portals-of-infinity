# 15 — A base que evolui: "A Vigília" (v0.2 — aprovada, protótipo em greybox)

Status: **aprovada pelo Franco em 27/12/2026** (D1 acampamento em volta do portal, D2 sem cronômetros, D3 lugares fixos, D4 nomes abaixo). Protótipo greybox implementado na cena do Planalto (menu: "A Vigília (protótipo)").

**Nomes aprovados:** A Vigília (The Vigil) · Santuário do NEXUS (Nexus Sanctum) · Fogueira (The Hearth) · Forja (The Forge) · Scriptorium · Torre de Ressonância (Resonance Spire). Os nomes antigos abaixo (Núcleo, Alojamento, Oficina, Arquivo, Farol) foram substituídos por estes.
Origem: ideia 4 do doc 14 (universo compartilhado), aprovada junto com as ideias 1, 2 e 7.

## 1. O problema que resolve
No teste de 02/12, os prêmios do NEXUS ficaram confusos ("o que eu ganhei?"). Parte da causa: Sucata, Liga Estelar e Fragmentos não serviam para nada ainda. A base dá a cada material um **destino visível**.

## 2. O que é
Um acampamento da tripulação montado **ao redor do primeiro portal de monólitos**, no Planalto dos Construtores. O NEXUS está ali, meio enterrado: a tripulação o encontrou e acampou em volta.
Conforme o jogo avança, o acampamento cresce e **começa a se fundir com as ruínas** — a tecnologia humana passa a usar materiais dos Construtores. Isso conta a história sem texto (ideia 7) e reforça a sensação de que a máquina observa (ideia 1).

## 3. O ciclo do jogo com a base
```
Exploração (missões) ──► Energia + Amostras Biológicas + Diários
        ▲                            │
        │                            ▼
Novos portais/mundos ◄── BASE ◄── NEXUS (gasta energia) ──► Sucata, Liga, Fragmentos, Cristais
```
- O NEXUS **continua sem dar energia** (ADR-007). Energia vem das missões.
- **Amostras Biológicas** vêm só da exploração (criaturas, plantas, ruínas). Assim a base precisa das duas coisas: girar o NEXUS **e** explorar. Para isso, a combinação *Espelho* do NEXUS passou a dar Liga Estelar no lugar de Amostra (27/12/2026).

## 4. As construções (lançamento: 5, cada uma com 3 níveis)
| Construção | Para que serve | Nível 1 → 2 → 3 | Materiais |
|---|---|---|---|
| **Núcleo do NEXUS** | Restaurar a máquina | 1: rodas funcionando · 2: o NEXUS passa a "falar" (falas que reagem às descobertas) · 3: desperta uma **nova frequência** | Fragmentos + Liga |
| **Alojamento** | Abrigar a tripulação | Vagas para 2 → 4 → 6 tripulantes; cenas de vínculo entre eles | Sucata + Liga |
| **Oficina** | Equipamento de expedição | 1: ferramentas básicas · 2: proteção contra o perigo de um mundo (frio, tempestade) · 3: equipamento avançado | Sucata + Liga |
| **Arquivo** | Estudar o que a exploração traz | Lê **diários** e decifra páginas da história (ideia 2); transforma coordenadas em rotas | Fragmentos + Amostras |
| **Farol do Limiar** | Abrir caminho para novos mundos | Cada nível estabiliza um portal novo (usa as **Coordenadas** que o NEXUS já dá) | Liga + Fragmentos + Cristais |

Valores (custos e quantidades) serão ajustados com o simulador do NEXUS, como foi feito nas probabilidades: a meta é que cada sessão de ~30 min termine com **pelo menos uma melhoria** possível.

## 5. Regras de design (propostas)
1. **Sem cronômetros.** Construir é imediato quando há material. Nada de "espere 4 horas" nem de pagar para acelerar — o jogo é pago e não terá isso.
2. **Lugares fixos**, não construção livre: cada construção tem seu espaço no acampamento. Mais barato de fazer, mais bonito (cada nível é montado à mão) e sem risco de layouts quebrados.
3. **Cada nível muda o visual** de verdade: lona e caixas → módulos montados → estruturas com cristais e peças dos Construtores.
4. **O NEXUS reage**: quando algo é construído, a máquina responde (uma fala, um brilho nos glifos). Não muda as chances do NEXUS.
5. **Nada se perde**: a base não é atacada nem roubada (isso é do ANTARCTICA, não do ALIENYX).

## 6. Como será feito (técnico, resumido)
- Conteúdo em pacotes (`base:camp.workshop`, etc.), como o NEXUS: expansões podem trazer construções novas.
- Estado da base numa seção própria do save, com versão e migração (doc 06).
- Lógica pura testável (custos, níveis, desbloqueios) separada da cena 3D.
- Primeiro em **greybox** (formas simples identificadas como provisórias) no Planalto dos Construtores; arte final depois.

## 7. Decisões para o Franco
- **D1 — O que é a base:** acampamento ao redor do portal (**recomendado**) · uma nave · os dois.
- **D2 — Cronômetros:** sem cronômetros (**recomendado**) · com espera.
- **D3 — Construção:** lugares fixos (**recomendado**) · construção livre.
- **D4 — Nomes:** "Acampamento do Limiar", "Farol do Limiar", "Arquivo"… aprovar ou sugerir outros.


## 8. O que o protótipo já faz (27/12/2026)
- 5 lugares fixos em volta do portal; cada construção mostra o nível (terreno marcado → lona → módulo → módulo com cristal).
- Painel com nível, efeito atual, próximo nível, custo (tem / precisa), requisitos e botão Construir/Melhorar. Salva na hora.
- O NEXUS está fisicamente no centro do acampamento: "E — Usar o NEXUS" abre a tela e o Voltar retorna à Vigília.
- Coletáveis no Planalto (uma vez por campanha): 6 amostras, 5 fragmentos de energia, 2 relíquias, 3 páginas de diário de 1897 (Fio 02).
- Efeitos reais: Santuário 1 = o NEXUS fala (resultados e construções); Santuário 2 = silhuetas no Códice; Scriptorium 1 = ler os diários.
- Efeitos que dependem de sistemas futuros aparecem marcados como "chega na fase X" (tripulação, mundos, combate, nova frequência).
- Botão "+ materiais (teste)" enquanto as missões não existem. Custos ainda não calibrados com simulação.
- Testes: 8 novos (custos, requisitos, níveis, efeitos, save, traduções) + checagens de fumaça.
