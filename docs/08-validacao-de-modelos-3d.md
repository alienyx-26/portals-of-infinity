# 08 — Procedimento de validação técnica e de licenciamento de modelos 3D

Status: **aprovado (02/12/2026)**. Vale para todo modelo vindo do Tripo e de qualquer outra ferramenta de IA.

## 1. Fato que muda o plano: licença do Tripo
Segundo o guia oficial do Tripo sobre uso comercial:
- **Plano gratuito:** o Tripo **retém todos os direitos** sobre entradas e saídas geradas por usuários gratuitos (Termos, seção 5.2.1). **Não há permissão de uso comercial.**
- **Planos pagos (Pro em diante, ~US$ 19,90/mês):** uso comercial permitido, inclusive em jogos.
- Atenção: alguns sites e até páginas antigas do próprio Tripo falam em "CC BY 4.0 no plano gratuito". Vale o guia oficial e os Termos vigentes; em caso de conflito, **tratar como não comercial**.

### Consequência para o projeto
| Situação | Pode entrar no jogo final? |
|---|---|
| Modelo gerado no plano **gratuito** | **Não.** Só como *placeholder* de protótipo, marcado e substituído antes de qualquer build pública |
| Modelo gerado em plano **pago ativo no momento da geração** | Sim, com registro de prova |
| Modelo feito à mão no Blender | Sim |

### Alternativas gratuitas (regra do CLAUDE.md)
1. Protótipos com primitivas e modelos placeholder (gratuito, sem risco).
2. Modelagem manual no Blender (gratuito; mais lento).
3. Geradores imagem→3D de código aberto, rodados em nuvem com GPU. Exigem checar a licença **do código e dos pesos do modelo** antes de usar; algumas licenças restringem regiões ou uso comercial.
4. Assinar o Tripo Pro **só quando a Fase 3 precisar de assets finais**, por meses pontuais, gerando em lote. O direito vale para o que foi gerado durante a assinatura — por isso a prova da data é obrigatória.

## 2. A imagem de entrada também precisa de licença
O modelo herda os problemas da imagem usada para gerá-lo.
| Origem da imagem | Situação |
|---|---|
| Arte própria / esboço próprio | Seguro |
| Gerador de imagem com IA | Conferir se o plano usado permite uso comercial; registrar |
| Imagem da internet, banco de imagens, captura de filme/jogo | **Proibido** |

## 3. Checklist de licenciamento (por modelo)
- [ ] Ferramenta e **plano ativo no momento da geração** (captura de tela da página de assinatura com data)
- [ ] ID da tarefa/geração na ferramenta
- [ ] Imagem de entrada arquivada + origem + licença
- [ ] Prompt usado (se houver)
- [ ] Versão dos Termos de Uso consultada (link + data)
- [ ] Exigência de atribuição? Se sim, adicionada a `docs/CREDITOS.md`
- [ ] Checagem de originalidade: o resultado não lembra personagem, criatura ou design existente (comparação visual + busca reversa de imagem do conceito)
- [ ] Linha preenchida em `assets/PROVENANCE.md`

Sem todos os itens marcados, o modelo recebe a etiqueta `placeholder` e não pode ir para build pública.

## 4. Checklist técnico (por modelo)
**No Blender**
- [ ] Escala real (1 unidade = 1 m), origem nos pés, frente para −Z
- [ ] Triângulos dentro do orçamento (`03-pipeline-de-assets.md`)
- [ ] Sem faces duplicadas, sem geometria solta, normais consistentes
- [ ] Malha retopologizada se for animada (deformação limpa em ombros, cotovelos, joelhos)
- [ ] UVs sem sobreposição indesejada
- [ ] Texturas PBR (albedo, normal, ORM) no tamanho do orçamento; sem iluminação "assada" no albedo
- [ ] Máximo de materiais: personagem ≤ 3, prop ≤ 2
- [ ] Rig testado (idle, caminhada, corrida, ação) — personagens e criaturas
- [ ] Exportado como `.glb` com nomes padronizados

**No Godot (automático)** — script `tools/validate_model.gd`, roda em modo headless:
- [ ] Contagem de triângulos e materiais por modelo
- [ ] Tamanho das texturas
- [ ] Caixa delimitadora compatível com o tipo (ex.: humanoide entre 1,4 m e 2,4 m)
- [ ] Número de ossos
- [ ] Presença de LODs
- [ ] Registro existente em `PROVENANCE.md`

**Teste visual e de desempenho**
- [ ] Aparência correta nos perfis Baixo, Médio e Alto
- [ ] Cena de benchmark: queda de FPS dentro do limite aceitável no iMac

## 5. Fluxo de aprovação
```
Gerado → [licença ok?] → Limpo no Blender → [técnico ok?] → validate_model.gd → [benchmark ok?] → Aprovado (commit)
             ↓ não                               ↓ não                ↓ falha            ↓ falha
        placeholder                        volta ao Blender      volta ao Blender   reduzir orçamento
```

## 6. Declaração de IA na Steam
Assets gerados por IA (imagens, modelos, texturas) precisam ser declarados no formulário de conteúdo da Steam e aparecem na página do jogo como "AI Generated Content Disclosure". Manter `assets/PROVENANCE.md` completo facilita esse formulário. Os Termos da OpenAI também proíbem apresentar Output de IA como feito por humanos.
