# ASUS ROG Strix G16 (G614JV): congelamentos totais aleatórios (também no Linux e também na bateria)

🇺🇸 [Read in English](README.md)

Relato para a comunidade sobre os congelamentos totais de um **ASUS ROG Strix G16 G614JV (2023, i9-13980HX)**. Inclui tudo o que testei entre setembro e dezembro de 2026 e os dados de monitoramento a cada segundo, até o segundo exato do congelamento. O objetivo é ajudar outros donos com o mesmo sintoma e facilitar mostrar à ASUS que **não é problema de software**.

Complementa o [lucas-zimerman/Asus-ROG-Strix-freeze-repository](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository). A análise do firmware do EC que ele fez ([issue #3](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/3)) é a melhor explicação que encontrei.

## Créditos
**Muito obrigado ao Lucas Zimerman ([@lucas-zimerman](https://github.com/lucas-zimerman))** e ao repositório dele, [lucas-zimerman/Asus-ROG-Strix-freeze-repository](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository). A engenharia reversa que ele fez do firmware do EC da ASUS ([issue #3](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/3)) e a lista de casos que ele reuniu ([issue #2](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/2)) guiaram boa parte desta investigação. **O repositório dele tem muito mais detalhes do que este, então leia primeiro.** Tudo abaixo que vem do trabalho dele está marcado com **[Lucas Zimerman]**. O resto (testes, logs, medições) é do meu notebook.

> **Situação: não resolvido** (dezembro/2026). O próximo passo é a assistência técnica da ASUS. Vou atualizar este repositório com o resultado.

## O notebook
| Item | Valor |
|---|---|
| Modelo | ROG Strix G16 **G614JV** (2023) |
| CPU / GPU | Intel Core **i9-13980HX** / RTX 4060 Laptop + Intel UHD |
| BIOS / EC | **G614JV.334** (a mais recente) / EC **0.53** |
| Microcódigo / Intel ME | 0x12F / 16.1.38.2676 |
| RAM | 2×16 GB DDR5-5600 (de terceiros; **também travava com a original**) |
| SSD | WD PC SN740 512 GB (original, fw 73101000) + um segundo NVMe (**também travou sem ele**) |

## Documentação completa (em inglês)
| Documento | Conteúdo |
|---|---|
| [docs/freeze-log.md](docs/freeze-log.md) | **Todos os travamentos, de setembro a dezembro/2026**: data, hora do boot, hora do travamento, tempo ligado, o que estava aberto e as condições (monitor, hub, carregador, modo de GPU, perfil) |
| [docs/tests.md](docs/tests.md) | **Todos os testes e mudanças**, em ordem, com o resultado de cada um |
| [docs/background-and-symptoms.md](docs/background-and-symptoms.md) | Como começou e todos os sintomas em detalhe (telas, linhas vermelhas, áudio, ventoinhas, LEDs), além dos desligamentos instantâneos e dos timeouts da GPU |
| [docs/firmware.md](docs/firmware.md) | Firmwares instalados comparados com as versões mais recentes |

## O sintoma
- **Congelamento total:** a imagem para e o mouse e o teclado não respondem. Não há tela azul nem reinício automático, e o sistema não volta sozinho. A única saída é segurar o botão de ligar.
- Às vezes o **LED da bateria pisca laranja** (no carregador).
- **Ventoinhas:** em outubro e novembro, muitas vezes aceleravam e ficavam altas. Em dezembro, com a imagem de fábrica, não reagiram.
- **Telas:** até outubro, a tela interna muitas vezes ficava **preta com linhas vermelhas piscando no topo** (modo híbrido; o monitor externo mostrava a área de trabalho congelada). Desde o fim de novembro a imagem só congela, sem linhas. Às vezes o **áudio fica preso em loop**.
- **Problemas secundários:** alguns **desligamentos instantâneos com a GPU em carga pesada** (jogos, OCCT) e alguns **timeouts da NVIDIA (0x141)** dos quais o Windows se recuperou. Veja [background-and-symptoms](docs/background-and-symptoms.md).
- **Nada fica registrado.** O Windows mostra só `Kernel-Power 41` com **BugcheckCode = 0**. Não há dump nem erro de hardware (WHEA), e nem o atalho de dump forçado pelo teclado funciona.
- **Quando acontece:** quase sempre **ocioso ou em uso leve**, às vezes só ao clicar para abrir o Chrome. Nunca logo depois de ligar.
- **Tempo entre ligar e travar:** de 26 min a 5 h 47 min. Em dias normais desde o fim de novembro, **23 de 25** travamentos aconteceram entre ~2 h 45 min e 3 h 05 min depois de ligar (ou de um reinício normal, um caso). As duas exceções vieram em sequência na noite de 12/12, só **~30 e ~26 min** depois de ligar (os mais curtos já registrados). Reiniciar "zera" a contagem. Em 07/12 a contagem bateu com o tempo desde que o notebook foi **ligado** (2 h 59 min), e não com o tempo do kernel do Windows (15 h 45 min, após retomar pela inicialização rápida). Isso sugere que a contagem recomeça com o hardware, não com o sistema (um caso).
- Começou **no mínimo no início de 2026**. Só passei a registrar em detalhe a partir de setembro/2026. Já foram dezenas de ocorrências.

## O que descartei (e como)
| Hipótese | Teste | Resultado |
|---|---|---|
| Meus programas (WSL, Docker, Hyper-V, apps) | **Cloud Recovery da ASUS** (imagem de fábrica pela BIOS), BIOS em padrão (F9), offline, nada instalado, sem WSL/hipervisor | **Travou duas vezes**: uma ainda na instalação de fábrica (2 h 23 min, sem o segundo SSD) e outra no Windows de fábrica limpo (5 h 47 min) |
| O Windows ou os drivers | **Ubuntu 26.04.1 rodando do pendrive** (nada instalado no notebook), só drivers livres, mesmo microcódigo 0x12F, ocioso | **Travou com 4 h 34 min**: tela, rede (nem ping/ARP) e kernel parados. O NMI watchdog com pânico estava ligado e **nada** saiu pelo netconsole |
| Carregador ou tomada | Uso **só na bateria** (modo silencioso, nada conectado) | **Travou também** |
| Segundo SSD | Removido | Travou |
| RAM | Original e de terceiros | Travou com as duas |
| Driver ou modo de GPU | NVIDIA 566.07 e 617.14; Intel 6790 e 7092; MUX Ultimate e Híbrido | Travou em todas as combinações |
| Integridade de Memória (HVCI) / hipervisor | Ligados e desligados | Travou nos dois casos |
| Perfil de desempenho | Silencioso, Desempenho e Turbo | Travou em todos |
| Estado do EC | **EC reset** (40 s no botão de ligar), em 07/11 | Travou de novo 2 dias depois |
| Consulta ao EC a cada segundo (programas de monitoramento) | 1 h 19 min consultando o EC a cada segundo | Não travou: consultar o EC não é gatilho |
| Conectar/desconectar o carregador como gatilho (sugerido por **[Lucas Zimerman]**) | 07/12: bateria → conectou → desconectou → conectou, com registro da tomada a cada segundo | **Não é gatilho.** Nenhum travamento perto das trocas; travou 15 min depois de conectar, com 2 h 59 min |
| Estresse | OCCT de CPU, GPU, VRAM, RAM e CPU+RAM (5–15 min cada) | Passou. **O travamento não depende de carga** |
| Malware e saúde da bateria | Varreduras e relatório da bateria | Limpo / bateria boa |

**Conclusão:** o travamento acontece sem Windows, sem driver, sem os meus programas e sem o carregador. **É defeito de hardware ou de firmware de baixo nível.**

## A melhor explicação até agora (hipótese), por Lucas Zimerman
**[Lucas Zimerman]** Resumo da análise de engenharia reversa do firmware do EC feita por ele ([issue #3](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/3)), nas BIOS 313 a 334 da família G614J*, diz o seguinte:
- Quando o sinal combinado de **"energia boa" (power-good)** da placa cai por um instante (provavelmente no regulador **VCCIN_AUX**, ou no DDR5 VDD2 / 3,3 V), o EC derruba na hora o **SYS_PWROK**. Isso desliga o regulador do núcleo da CPU **sem reset e sem desligar o notebook**, que fica "congelado, mas ligado".
- O **LED laranja rápido** é o estado de "erro de carga" do EC. O EC continua funcionando e só percebe que o resto parou. Por isso não há LED na bateria, mas o travamento é o mesmo.
- Isso bate com tudo o que vejo: nenhum registro, nenhum pânico ou mensagem do NMI no Linux (a CPU fica sem tensão no núcleo), ventoinhas sem reagir nos travamentos recentes e o EC ainda respondendo ao botão.
- **Nenhuma BIOS corrige:** a reação da placa não mudou da 313 à 334. As atualizações só removeram alguns gatilhos.

Os meus dados acrescentam dois pontos à análise dele:
1. **Acontece também só na bateria.** O notebook dele nunca travou na bateria.
2. No Linux, o pacote da CPU **nunca entrou em PC6/PC8/PC10** durante a sessão inteira e mesmo assim travou. Então os estados profundos de pacote **não são necessários**. Os núcleos usavam C6/C7.

Isto é **hipótese**, não diagnóstico da ASUS.

## Outros achados (para técnicos)
- **Evento HAL 21** em toda sincronização de hora: o método ACPI `_SRT` da BIOS 334 falha (`_SRT timeout fail`) e o relógio da placa não é atualizado. Outro dono de G614JV na BIOS 334 relata o mesmo ([fórum ROG](https://rog-forum.asus.com/t5/rog-strix-series/g614jv-bios-334-acpi-firmware-bug-causing-system-freezes/td-p/1157154)). Não há ligação de tempo comprovada com os congelamentos.
- **Registro "erro de boot" PHAT / HwErrRec** (Health = 0): aparece no boot logo depois de um desligamento anormal. É consequência, não causa.
- **O Windows Update ofereceu uma cápsula da BIOS 331**, mais antiga que a 334 instalada. Removi antes de reiniciar. Fique atento.
- Os erros ACPI do Ubuntu no boot (duplicatas `_UPC/_PLD`, `TZ.THRM`, `TPL1`, `SEN2` e `WQ00` ausentes) são ruído conhecido da BIOS, sem relação de tempo com os travamentos.
- SMART limpo nos dois SSDs.

## Próximos testes
1. **Ubuntu do pendrive com `intel_idle.max_cstate=1`** (núcleos limitados a C1), 2 sessões de 7 h ou mais: as trocas de estado de ociosidade são o gatilho?
2. **MemTest86**, uma passada completa.
3. Opcional: **desligamento completo × inicialização rápida**, para confirmar que a contagem de ~3 h começa ao ligar.
4. **Assistência ASUS**, pedindo diagnóstico de placa, CPU e alimentação, com teste longo (6 h ou mais) em uso leve antes da devolução.

## Dados deste repositório
| Caminho | O que é |
|---|---|
| [`data/`](data/README.md) | **Todos os logs de 1 segundo** (27/11, teste de fábrica 06/12 02:04, 06/12 12:30, Ubuntu 06/12 19:05, teste do carregador 07/12 10:56, RAM recolocada, noite de 08/12 00:04), descritos em data/README.md |
| `data/2026-12-06_ubuntu-live/monitor-linux.ndjson` | Uma linha JSON por segundo, das 14:37:39 até **19:05:23 (travamento)**, no Ubuntu do pendrive. Campos: % CPU, interrupções, estados de pacote (`pc2…pc10`), potência do pacote, temperaturas da CPU e do NVMe, contagem de SMI, GPE/SCI, tomada/bateria e processos principais |
| `data/2026-12-06_windows-12-30/*.ndjson` | Windows, uma linha por segundo até o **travamento das 12:30:58** (1 h 09 min depois de ligar). O arquivo das 12:29:52 também consulta o EC (temperatura da CPU, ventoinhas) |
| `tools/windows/monitor-segundo.ps1` | O monitor de 1 segundo para Windows (PowerShell; grava cada linha direto no disco, para o último segundo sobreviver ao travamento) |
| `tools/linux/` | O kit do Ubuntu do pendrive: monitor de 1 segundo (`monitor-linux.py`), preparação da sessão (pânico no NMI watchdog, netconsole, journal persistente) e coleta depois do travamento |

Horários locais (UTC−03:00).

Informações pessoais (nomes, números de série, nome do computador, endereços IP/MAC, dados de conta) foram removidas. Por isso os logs brutos de eventos do Windows e os inventários de hardware não foram publicados.

## Se você tem o mesmo problema
- Registre o seu caso (modelo, BIOS, LED, tomada ou bateria, ocioso ou em carga) na [enquete do lucas-zimerman](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/1), ou abra uma issue aqui.
- Antes de pagar reparo, faça o **teste com Linux pelo pendrive**. Se travar lá também, o técnico não pode culpar o Windows ou os drivers.
- **[Lucas Zimerman]** Em cada travamento, anote: a hora, o LED, se estava na tomada ou na bateria, o que estava fazendo e se havia algum dispositivo USB-C sendo alimentado pelo notebook.

## Referências
- [Asus-ROG-Strix-freeze-repository: análise do firmware do EC (issue #3)](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/3) e [lista de casos (issue #2)](https://github.com/lucas-zimerman/Asus-ROG-Strix-freeze-repository/issues/2)
- Fórum ROG:
  - [G614JV BIOS 334](https://rog-forum.asus.com/t5/rog-strix-series/g614jv-bios-334-acpi-firmware-bug-causing-system-freezes/td-p/1157154)
  - [G16 LED laranja + travamento](https://rog-forum.asus.com/t5/gaming-notebooks/g16-battery-indicator-flashing-orange-and-system-freezing/td-p/1017434)
  - [G614JI random freeze](https://rog-forum.asus.com/t5/rog-strix-series/rog-strix-g16-g614ji-random-freeze/td-p/955097)
  - [G814JI, hardware confirmado](https://rog-forum.asus.com/t5/gaming-notebooks/asus-rog-strix-g814ji-keeps-on-freezing-with-blinking-orange/td-p/1005261)
- [Downloads de BIOS do G614JV (ASUS)](https://www.asus.com/supportonly/g614jv/helpdesk_bios/)

*Nas minhas anotações, FATO = medido ou registrado e HIPÓTESE = explicação plausível ainda por testar.*
