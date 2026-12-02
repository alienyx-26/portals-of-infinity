# 03 — Pipeline de assets 3D

Status: **aprovado (02/12/2026)**

## 1. Fluxo
```
Conceito (imagem IA)  →  Imagem→3D (Tripo / Meshy / alternativa grátis)
      →  Blender: limpeza, retopologia, UVs, texturas, escala, rig
      →  Animação (Mixamo grátis ou Blender)
      →  Exportação .glb  →  Godot (import automático)  →  Teste de desempenho
```

## 2. Ferramentas e alternativas gratuitas
| Etapa | Prevista | Alternativa gratuita | Atenção |
|---|---|---|---|
| Conceito | Ferramentas de imagem IA | Esboço próprio + IA gratuita | Registrar prompt e ferramenta em `assets/PROVENANCE.md` |
| Imagem→3D | Tripo AI (Meshy como alternativa) | Plano gratuito só para protótipo; modelagem manual; geradores open source em nuvem (checar licença do código e dos pesos) | **O plano gratuito do Tripo não permite uso comercial.** Assets finais só de plano pago ativo na data da geração. Procedimento completo em `08-validacao-de-modelos-3d.md` |
| Edição | Blender | Blender (gratuito) | — |
| Rig humanoide | Blender Rigify | Mixamo (gratuito, conta Adobe) | Mixamo exige upload do modelo |
| Animação | Mixamo + Blender | Mixamo | — |

## 3. Orçamentos (perfil Médio, iMac Intel)
| Tipo | Triângulos (LOD0) | Texturas | Ossos |
|---|---|---|---|
| Personagem principal | 20–40 mil | 2K (base, normal, ORM) | ≤ 70 |
| Personagem secundário | 10–20 mil | 1K–2K | ≤ 60 |
| Criatura grande | 30–60 mil | 2K | ≤ 90 |
| Prop / artefato | 500–5 mil | 512–1K | — |
| Cena de planeta (total visível) | ≤ 1,5 milhão | — | — |

- LODs: LOD1 a 50%, LOD2 a 20% (o Godot gera LODs automaticamente na importação; revisar).
- Texturas em formato comprimido (VRAM compressed) no import.

## 4. Checklist de entrada de um modelo (resumo — versão completa em `08-validacao-de-modelos-3d.md`)
- [ ] Escala real (1 unidade = 1 metro), origem nos pés, olhando para -Z (padrão Godot)
- [ ] Malha limpa: sem faces duplicadas, normais corretas, dentro do orçamento
- [ ] UVs sem sobreposição indesejada; texturas PBR nomeadas (`_albedo`, `_normal`, `_orm`)
- [ ] Rig testado com animação de caminhada e idle
- [ ] Exportado como `.glb` em `assets/models/<categoria>/<id>/`
- [ ] Registrado em `assets/PROVENANCE.md`
- [ ] Teste no Godot: aparência + FPS na cena de benchmark

## 5. Onde ficam os arquivos
- **No repositório (Git LFS):** `.glb`, texturas finais, áudio final.
- **Fora do repositório (pasta em nuvem, ver `09-backup-e-protecao.md`):** `.blend` de trabalho, texturas-mestre em 4K, imagens de conceito e de entrada, exportações brutas da IA e provas de licença. Evita encher o disco e o repositório.
