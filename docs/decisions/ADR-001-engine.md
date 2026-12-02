# ADR-001 — Engine e versão

- Data: 02/12/2026
- Estado: **Aceito** (Franco, 02/12/2026)

## Contexto
Dev solo; iMac 2019 (Core i5 6 núcleos, 8 GB RAM, Radeon Pro 560X 4 GB, macOS 15.7.9, disco quase cheio); Mac novo planejado; desenvolvimento assistido pelo Claude Code; visual cinematográfico estilizado; lançamento na Steam.

## Decisão
- **Godot 4, série 4.7** (estável atual), edição padrão (GDScript), não .NET.
- **GDScript com tipagem estática.**
- Versão exata: **`4.7.2-stable`** (patch mais recente em godotengine.org/download em 02/12/2026; build universal Intel + Apple Silicon). Instalado e confirmado em 02/12/2026: `4.7.2.stable.official.ed1daf0bf` em `/Applications/Godot.app`.
- Renderer do iMac: definido pelo teste da Fase 1 (ver `ADR-004`).

## Política de atualização
- Patches 4.7.x: permitidos entre etapas, após commit + tag `pre-godot-<versao>`.
- Nova série (4.8+): só entre fases, após o primeiro patch `.1`, com aprovação do Franco e testes passando.

## Alternativa considerada
Unreal Engine 5: teto visual superior, mas Nanite/VSM exigem Apple Silicon M2+ no Mac, alto consumo de disco e de RAM (8 GB é insuficiente), assets binários que o Claude Code não edita. Detalhes em `docs/01-avaliacao-tecnica.md`.

## Consequências
- (+) Projeto inteiro em texto, editável e revisável pelo Claude Code
- (+) Roda no iMac atual e no futuro Mac
- (+) Sem royalties
- (−) Teto visual menor → compensado com direção de arte estilizada e perfis de qualidade
- (−) Porting para consoles exige parceiro especializado
