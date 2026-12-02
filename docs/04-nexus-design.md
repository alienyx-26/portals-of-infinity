# 04 — NEXUS: design e limites éticos/legais

Status: **aprovado (02/12/2026)**

## 1. O que é o NEXUS na história
Uma máquina ancestral encontrada na nave-mãe da rede de portais. Ela "sintoniza" frequências do universo: cada giro alinha símbolos que revelam coordenadas, aliados, artefatos e eventos. Narrativamente, quem domina o NEXUS controla para onde a rede abre — por isso as forças antagonistas querem destruí-lo.

## 1.1 Identidade do NEXUS — cinco pilares (aprovados pelo Franco)
O NEXUS é mecânica central e marca registrada do jogo, não um minijogo de sorte.

1. **Mistério.** O NEXUS é a peça mais antiga da rede de portais. No início, metade dos símbolos é desconhecida (glifos apagados). Decifrá-los ao longo da campanha revela a história da civilização ancestral — o NEXUS também é um narrador.
2. **Exploração.** Novas **frequências** (conjuntos de rolos) são encontradas nos planetas: ruínas, artefatos, civilizações. Explorar mais = NEXUS mais rico. Algumas combinações revelam **coordenadas** de regiões secretas.
3. **Combinações.** Símbolos combinam por categoria (Guerreiro + Arma, Cristal + Portal…). Há combinações conhecidas, combinações a descobrir e combinações lendárias com pistas espalhadas pelo mundo.
4. **Descobertas.** Um **Códice do NEXUS** registra cada combinação encontrada, com ilustração e fragmento de lore. Completar páginas do Códice concede recompensas fixas. O Códice fica no perfil do jogador (`06-salvamento.md`).
5. **Progressão garantida.** Medidor de ressonância, recompensas fixas do Códice e personagens de história fora da sorte garantem que todo jogador avança. A sorte decide *quando* e *em que ordem*, nunca *se*.

## 2. Por que precisamos de cuidado
Uma máquina de rolos parece um caça-níquel. Três riscos concretos:
- **Lei brasileira:** o ECA Digital (Lei 15.211/2025), em vigor desde 17/03/2026, proíbe caixas de recompensa em jogos direcionados a crianças e adolescentes ou de acesso provável por eles. A definição oficial abrange itens aleatórios adquiridos com dinheiro real **ou com moeda do próprio jogo** obtida por microtransação.
- **Classificação etária:** sistemas como ESRB/PEGI e a classificação indicativa brasileira podem elevar a faixa etária quando há "jogo de azar simulado".
- **Lojas:** Apple e Google exigem divulgação de probabilidades em itens aleatórios pagos.

**Revisão jurídica antes do lançamento é recomendada.** Este documento é uma diretriz de design, não parecer jurídico.

## 3. Regras de design (obrigatórias)
1. **A energia do NEXUS só vem de jogar:** explorar, vencer combates, completar missões, descobrir artefatos. Nunca é vendida, nunca é convertível a partir de qualquer moeda comprável.
2. **Não existe moeda premium no jogo.** O modelo aprovado é premium com expansões: expansões vendem conteúdo fixo e conhecido (capítulos, planetas, personagens), **nunca** giros, energia ou recompensas aleatórias.
3. **Habilidade e escolha importam**, não só sorte:
   - O jogador escolhe a *frequência* (qual conjunto de rolos usar, ligado ao planeta/missão atual).
   - Pode *travar* um rolo por giro usando um cristal ganho na campanha.
   - Personagens da equipe dão bônus de sintonia (ex.: uma cientista aumenta a chance de símbolos de Artefato).
4. **Garantias visíveis:** um medidor de "ressonância" enche a cada giro; ao completar, o próximo resultado é garantido de alto nível. Nada importante fica inalcançável.
5. **Probabilidades consultáveis** no próprio jogo (painel "Leituras do NEXUS").
6. **Personagens de história nunca dependem de sorte**: protagonistas e aliados-chave entram pela narrativa. O NEXUS acelera, revela e complementa — não tranca conteúdo principal.
7. **Sem pressão artificial:** sem temporizadores de "volte em 4 horas", sem ofertas de "último giro".

## 4. Loop proposto
```
Missão/Exploração → ganha Energia + Cristais
        ↓
NEXUS: escolhe frequência → gira → trava rolos (opcional) → resolve combinação
        ↓
Resultado: recurso | equipamento | coordenada de planeta | evento narrativo | encontro com aliado
        ↓
Ressonância sobe → garantia de resultado alto
```

## 5. Teste técnico
- Simulação headless de 100 mil giros por versão de balanceamento.
- Testes unitários para: pesos, combinações, garantia de ressonância, efeito de travas e bônus da equipe.
- Seed fixa para reproduzir qualquer resultado reportado por jogadores.
