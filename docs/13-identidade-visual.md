# ALIENYX: BEYOND THE GATE
## Guia Oficial de Identidade Visual
**Versão 1.0 — Dezembro de 2026**

**Projeto:** ALIENYX: BEYOND THE GATE  
**Direção artística:** Mistério, ficção científica e fantasia ancestral  
**Plataformas iniciais:** PC/Mac na Steam (ADR-002). Mobile: identidade preparada desde já, lançamento posterior — ver nota N1  
**Engine:** Godot 4.7.2 — validada no iMac (ADR-001, ADR-004)

---

# 1. Essência da identidade

ALIENYX: BEYOND THE GATE é uma aventura cinematográfica ambientada em um universo onde civilizações ancestrais, tecnologias desconhecidas e mundos esquecidos se encontram.

A identidade visual deve transmitir:

- Mistério: existem respostas escondidas além do que conhecemos.
- Grandiosidade: estruturas monumentais e mundos extraordinários.
- Antiguidade: vestígios de civilizações que existiam muito antes da humanidade.
- Tecnologia: mecanismos alienígenas sofisticados, com funcionamento desconhecido.
- Descoberta: cada portal representa a possibilidade de encontrar algo extraordinário.

**Princípio central:** o jogador deve sentir que está entrando em um universo antigo, imenso e ainda não compreendido.

# 2. Logotipo oficial

O logotipo completo aprovado é a referência principal da identidade visual.

### Elementos visuais

- Portal circular monumental como elemento central.
- Núcleo luminoso representando energia e conexão entre mundos.
- Inscrições e símbolos ancestrais ao redor da estrutura.
- Materiais que misturam pedra antiga e tecnologia alienígena.
- Iluminação em azul, violeta e detalhes dourados.
- Nome ALIENYX: BEYOND THE GATE integrado à composição.

### Regras de utilização

1. Preservar as proporções e a composição original.
2. Não distorcer o símbolo.
3. Evitar cores fora da paleta oficial.
4. Manter contraste suficiente para fundos claros e escuros.
5. Criar versões horizontal, vertical, símbolo isolado e ícone de aplicativo.

O logotipo completo é a referência institucional. As versões simplificadas devem preservar o reconhecimento do portal.

# 3. Paleta oficial de cores

| Cor | Código | Aplicação |
|---|---|---|
| Obsidian | `#11131D` | Fundos e ambientes escuros |
| Deep Cosmos | `#282B50` | Atmosfera e superfícies profundas |
| Mystic Violet | `#7863C8` | Energia e fenômenos misteriosos |
| Ancient Light | `#A7C9E8` | Luz, hologramas e energia |
| Old Gold | `#B89B63` | Inscrições e detalhes ancestrais |

### Direção de utilização

- Obsidian e Deep Cosmos devem formar a base visual.
- Mystic Violet deve representar energia desconhecida.
- Ancient Light deve representar iluminação e ativação tecnológica.
- Old Gold deve ser utilizado com moderação, transmitindo antiguidade e importância.

Evitar excesso de neon, cores saturadas e iluminação artificial em todos os elementos.

# 4. Tipografia

### Títulos e elementos de destaque

**Orbitron**

Aplicação:
- Títulos de capítulos.
- Menus principais.
- Identificação de tecnologias.
- Interfaces futuristas.

### Textos narrativos e informativos

**Inter**

Aplicação:
- Diálogos.
- Descrições de personagens.
- Inventário.
- Menus secundários.
- Configurações e informações gerais.

### Inscrições ancestrais

Utilizar uma linguagem gráfica própria, com símbolos geométricos originais. Não utilizar simplesmente letras convencionais para simular uma civilização alienígena.

O logotipo deve preservar seu desenho próprio, sem depender exclusivamente de uma fonte tipográfica.

# 5. Linguagem visual do universo

### Arquitetura

- Portais monumentais.
- Templos e estruturas colossais.
- Construções com geometria desconhecida.
- Corredores subterrâneos.
- Ruínas parcialmente cobertas pela natureza.
- Estruturas que aparentam ter milhares de anos.

### Planetas e ambientes

Cada planeta deve ter identidade visual própria.

Podemos explorar:
- Planícies alienígenas.
- Florestas de espécies desconhecidas.
- Montanhas monumentais.
- Oceanos e atmosferas exóticas.
- Cidades abandonadas.
- Regiões com fenômenos energéticos.

### Criaturas

As criaturas devem parecer pertencentes ao universo de ALIENYX.

Diretrizes:
- Anatomia coerente.
- Silhuetas reconhecíveis.
- Características biológicas originais.
- Diferentes escalas e comportamentos.
- Aparência integrada ao ambiente de origem.

Evitar criaturas genéricas ou reproduções de personagens e monstros conhecidos.

# 6. Diretrizes para Tripo AI

O Tripo AI será utilizado para criar personagens, criaturas, objetos, artefatos e elementos de cenário.

### Padrão de criação

Cada modelo deverá considerar:

1. Identidade visual do universo.
2. Geometria coerente e sem defeitos.
3. Materiais PBR sempre que possível.
4. Escala consistente.
5. Topologia adequada ao uso pretendido.
6. Possibilidade de otimização para dispositivos móveis.

### Personagens

Para personagens humanoides:
- Preferir modelos preparados para rigging.
- Verificar articulações e deformações.
- Preparar compatibilidade com esqueleto e animações.
- Criar versões de qualidade diferentes quando necessário.

### Formato de exportação

Formato preferencial: **GLB / glTF 2.0**.

O Blender poderá ser utilizado para ajustes de geometria, materiais, escala, rigging e otimização antes da importação no Godot.

### Registro de procedência

Registrar:
- Ferramenta utilizada.
- Plano e licença aplicáveis.
- Data de criação.
- Origem do modelo.
- Alterações realizadas.
- Permissão de uso comercial.

Os limites de polígonos e texturas serão definidos e testados durante os protótipos. Não serão tratados como regras definitivas antes de medir o desempenho.

# 7. Diretrizes para Godot

O Godot será responsável pela apresentação e execução da experiência.

### Direção visual

- Iluminação cinematográfica, sem comprometer o desempenho.
- Materiais PBR.
- Partículas para fenômenos energéticos.
- Efeitos atmosféricos controlados.
- Animações fluidas.
- Ambientes com profundidade visual.
- Interfaces consistentes com a identidade ALIENYX.

### PC

Priorizar:
- Maior qualidade de texturas.
- Iluminação e sombras mais detalhadas.
- Maior distância de renderização.
- Efeitos atmosféricos adicionais.

### Dispositivos móveis

Priorizar:
- Geometria otimizada.
- Texturas com resolução adequada.
- Iluminação simplificada quando necessário.
- Quantidade controlada de partículas.
- Interface adaptada ao toque.
- Carregamento eficiente de ambientes.

O objetivo é preservar a mesma identidade visual nas duas plataformas, adaptando a qualidade técnica ao equipamento.

# 8. Interface e experiência visual

A interface deverá parecer parte do próprio universo.

Referências visuais:
- Painéis holográficos discretos.
- Elementos geométricos.
- Símbolos ancestrais.
- Linhas luminosas.
- Transições suaves.
- Animações que transmitam tecnologia sofisticada.

Evitar interfaces excessivamente carregadas ou com aparência de painel genérico de ficção científica.

# 9. Regras fundamentais de consistência

1. Toda produção deve respeitar a paleta oficial.
2. Toda criatura deve pertencer visualmente ao universo.
3. Toda tecnologia deve ter uma linguagem visual coerente.
4. Os portais devem manter elementos reconhecíveis da identidade central.
5. O NEXUS deve compartilhar a linguagem ancestral e tecnológica do universo, mas possuir personalidade visual própria.
6. A experiência mobile deve preservar a identidade da versão PC.
7. Toda arte criada com IA deve ter sua procedência documentada.
8. Nenhum elemento visual de outra propriedade intelectual deve ser copiado.

# 10. Próximas etapas

**Etapa 1 — Identidade:** aprovar este documento e preservar o logotipo oficial.

**Etapa 2 — Biblioteca visual:** criar referências oficiais de personagens, criaturas, portais, arquitetura e ambientes.

**Etapa 3 — Tripo AI:** realizar os primeiros testes de criação de modelos 3D.

**Etapa 4 — Godot:** criar uma cena de demonstração com um portal, iluminação, atmosfera e personagem.

**Etapa 5 — Validação:** testar a qualidade visual e o desempenho no PC e em dispositivos móveis.

---

## Princípio definitivo

**ALIENYX: BEYOND THE GATE deve ser reconhecido pelo seu universo, não apenas pelo seu logotipo.**

Cada personagem, planeta, portal, criatura, artefato e interface deve transmitir a sensação de pertencer ao mesmo mundo.

**A JOURNEY BEYOND THE KNOWN UNIVERSE.**

---

# Anexo — Notas técnicas de adoção (Claude, 02/12/2026)

Status do guia: **adotado como referência**, com os ajustes abaixo. Onde houver conflito, as notas valem até o Franco decidir diferente.

**N1 — Plataformas.** O ADR-002 define PC/Mac na Steam primeiro. Lançar mobile junto multiplica o trabalho (interface de toque, desempenho, modelo de negócio). Decisão proposta: tudo é desenhado para **poder** ir ao mobile (perfis de qualidade, UI escalável), mas o lançamento mobile vem depois do PC. Pendente: confirmação do Franco.

**N2 — Logotipo e portais.** As regras "preservar a composição original" e "os portais devem manter elementos reconhecíveis da identidade central" ficam **suspensas** até o redesenho do anel do portal: o anel com inscrições e peça em V no topo lembra o portal de uma franquia conhecida (ver `assets/PROVENANCE.md`). O logo atual é referência de **clima** (cores, materiais, grandiosidade), não de forma. Ver também o Fio 01 em `narrativa/fios-em-aberto.md`: o símbolo dentro do universo precisa ser um glifo próprio.

**N3 — Fontes (verificado nos arquivos oficiais do Google Fonts).** Orbitron e Inter têm licença SIL Open Font License: gratuitas, uso comercial permitido, podem ser incluídas no jogo.
| Idioma / conjunto | Orbitron (207 glifos) | Inter (2.849 glifos) |
|---|---|---|
| Português, espanhol, francês, alemão, italiano | ✅ | ✅ |
| Polonês, tcheco, turco | ❌ | ✅ |
| Cirílico, grego | ❌ | ✅ |
| Japonês, chinês, coreano | ❌ | ❌ |
| Símbolos ◆ ★ ✦ | ❌ | parcial |

Consequências: Orbitron só para títulos curtos em idiomas latinos ocidentais, com **fallback automático para Inter**; para japonês/chinês/coreano, fallback para uma fonte Noto CJK (também OFL). A interface não pode depender de ◆ ★ ✦ em texto — usar ícones desenhados.

**N4 — Contraste da paleta (texto sobre fundo, padrão WCAG: mínimo 4,5:1 para texto pequeno).**
| Cor do texto | Sobre Obsidian | Sobre Deep Cosmos |
|---|---|---|
| Ancient Light | 10,7:1 ✅ | 7,8:1 ✅ |
| Old Gold | 7,0:1 ✅ | 5,1:1 ✅ |
| Mystic Violet | 3,9:1 ⚠️ | 2,9:1 ❌ |

Mystic Violet fica para **títulos grandes, brilhos e efeitos**, nunca para texto pequeno.

**N5 — Cores funcionais (complemento à paleta).** O jogo precisa de cores que comuniquem regras: níveis do NEXUS (comum, incomum, raro, lendário), sucesso, alerta, perigo. Serão derivadas da paleta (ex.: lendário = Old Gold mais claro) e testadas para daltonismo. Até lá, o protótipo do NEXUS mantém as cores atuais.

**N6 — Tripo AI.** Complementa a seção 6: modelos do **plano gratuito do Tripo não têm direito de uso comercial** (doc 08). Assets finais só de plano pago ativo na data da geração.

**N7 — Limites de polígonos.** De acordo com o guia: os orçamentos do doc 03 são valores iniciais, confirmados por medição no protótipo.
