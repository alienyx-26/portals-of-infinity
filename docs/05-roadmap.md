# 05 — Plano de desenvolvimento por fases

Status: **aprovado (02/12/2026)**. Cada fase só começa após aprovação explícita do Franco.

Toda fase entrega: objetivo, arquitetura, tarefas, implementação, testes, medição de desempenho e documentação atualizada.

## Pré-requisitos da Fase 1 (bloqueadores)
- [x] ≥ 30 GB livres no disco do iMac (73 GB em 02/12/2026; manter acima de 20 GB)
- [ ] Conta GitHub com 2FA e repositório privado criado (etapa 1.1)
- [x] Backup em nuvem definido: GitHub + Google Drive (sem disco externo por ora)

## Fases
| Fase | Nome | Objetivo | Entrega demonstrável |
|---|---|---|---|
| **0** | Fundação | Decisões técnicas e documentação | Pacote de documentos aprovado ✔ em revisão |
| **1** | Esqueleto técnico | Base sólida para todo o resto (detalhe abaixo) | Projeto abre, troca de cena, salva/carrega com segurança, registra conteúdo, testes passam, renderer do iMac definido por medição |
| **2** | Protótipo do NEXUS | Regras puras + interface de rolos com efeitos | NEXUS jogável: frequências, travas, ressonância, Códice; simulação de 100 mil giros — **implementado (doc 12, ADR-007)** |
| **3** | Equipe e personagens | Atributos, personalidade, vínculos, inventário, equipamentos | Recrutar, equipar e evoluir 4 personagens; **1 personagem 3D pelo pipeline completo** com validação técnica e de licença |
| **4** | Exploração | Terceira pessoa, câmera, 1 planeta em greybox | Andar pelo planeta, descobrir artefatos e frequências do NEXUS, encontrar criatura |
| **4.5** | Protótipo de combate | 1 semana, cinza, decidir formato | Franco joga e aprova o formato (`11-proposta-de-combate.md`) |
| **5** | Combate tático | Formato aprovado, IA, 5 arquétipos de inimigo | Combate completo com a equipe da Fase 3 |
| **6** | Fatia vertical | Capítulo 1 de ponta a ponta, 1 planeta polido | **Marco de validação**: 20–30 min com qualidade final. Decidir antes de produzir conteúdo em massa |
| **7** | Produção de conteúdo | Planetas, capítulos, personagens | Capítulos 2+ conforme a narrativa |
| **8** | Polimento | Otimização, acessibilidade, localização, balanceamento, perfil Alto no Mac novo | Build candidata |
| **9** | Lançamento | Página Steam, demo, trailer, testes externos | Demo pública → lançamento → primeira expansão |

## Fase 1 detalhada (proposta, para aprovar antes de começar)
Etapas curtas; cada uma termina com teste, medição quando aplicável, STATUS e commit.

| Etapa | Entrega | Testado por |
|---|---|---|
| 1.1 | Instalar Godot 4.7.2 e Git LFS; criar repositório, `.gitignore`, `.gitattributes`, push inicial | Clone limpo em outra pasta abre o projeto |
| 1.2 | **Teste de renderer no iMac** (Compatibility, Mobile, Forward+) | Tabela preenchida no ADR-004 |
| 1.3 | Estrutura de pastas, autoloads vazios, GUT instalado, teste headless funcionando | `godot --headless` roda 1 teste |
| 1.4 | `ContentRegistry` + manifesto do pacote `base` + validador de conteúdo | Testes de registro e de IDs |
| 1.5 | `SaveService` completo (envelope, seções, escrita atômica, backups, perfil, migração de exemplo) | Os 5 testes de `06-salvamento.md` |
| 1.6 | `SceneRouter` com transição de portal, `Settings` com perfis de qualidade, localização pt-BR/en | Troca de cena + troca de perfil + troca de idioma |
| 1.7 | Rotina de backup ativa (GitHub + Google Drive) + primeiro teste de restauração | Restauração documentada |

## Decisões pendentes
1. **Formato de combate** (antes da Fase 4.5): B — turnos com movimento livre *(recomendado)*, A — grade, ou C — tempo real com pausa.
2. Tamanho da equipe em campo: 3 ou 4.
3. Assinatura do Tripo Pro: só quando a Fase 3 precisar de assets finais (recomendado) — confirmar.
