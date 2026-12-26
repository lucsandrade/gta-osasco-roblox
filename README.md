# GTA Osasco — Roblox Edition (Full HD RP • Launch v1.0)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v32 — Launch v1.0** (TeamCreate — pronta para publicação!)

## Novidades da v32 — Launch v1.0
- **Mapa inteiro populado com `6.174` prédios HD**:
  - Adicionados mais **`2.200` edifícios** (`BldgFillFull_1..14`: `1.400` alinhados às ruas restantes + `800` no miolo dos lotes externos; `668` torres de vidro + `1.532` prédios/sobrados paulistas), com **`0/2.200` sobreposições ao asfalto**.
  - Distribuição final: **Centro `796`** • **Anel interno `1.713`** • **Bairros externos `3.665`** = **`6.174` prédios texturizados em 4 faces**.
  - `StreamingTargetRadius` ajustado para **`640`** (horizonte mais bonito mantendo `StreamingEnabled = true` e `StreamingMinRadius = 192`).
  - Memória no Playtest: **`Instances = 127,0 MB`** e **`BaseParts = 122,7 MB`** (`27.887` peças totais).
- **Velocidade e dirigibilidade rebalanceadas (controle suave de cidade)**:
  - `VW Gol Mi 1997`: `maxSpeed 86 → 54` (**`~78 km/h`**)
  - `Fiat Palio Weekend`: `maxSpeed 92 → 58` (**`~84 km/h`**)
  - `Fiat Strada Nova`: `maxSpeed 96 → 61` (**`~88 km/h`**)
  - `Táxi Osasco`: `maxSpeed 98 → 62` (**`~90 km/h`**)
  - `Sedan Executivo`: `maxSpeed 108 → 68` (**`~98 km/h`**)
  - `Viatura GCM Osasco`: `maxSpeed 116 → 74` (**`~107 km/h`**)
  - `Ônibus Linha 001`: `maxSpeed 72 → 46` (**`~66 km/h`**)
  - Aceleração suavizada (`56 → 32 * accel`), frenagem progressiva (`112 → 90`), ré controlada (`0.42 → 0.38`), curva estável e velocímetro calibrado (`×1.45`).
  - Tráfego IA também ajustado ao ritmo urbano (`Ônibus = 20`, carros `24..34`).

## Destaques Anteriores (v27–v31)
- **v31**: **`42` carros IA dinâmicos** no grafo real de **470 nós** (faixa direita, Calçadão protegido, frenagem para semáforos/jogadores e reciclagem por proximidade).
- **v30**: Asfalto HD uniforme (`rbxassetid://267978269`) em **`5.591 / 5.591`** ruas e cruzamentos (`0` sem textura).
- **v29**: Menu padrão do `TAB` (`PlayerList`) desativado e atalho principal do Mapa movido para **`[N]`** (`TAB` segue como atalho secundário).
- **v28**: Cruzamentos limpos (`0/686` calçadas, `0/300` meios-fios, `0/1.774` prédios originais invadindo pista), faróis/lanternas sem quadrados flutuantes e HUD livre do Chat/TopBar.
- **v27**: `7.225` degraus de colisão removidos, piso único contínuo, Drift no `[Shift]`, câmera traseira suave, 4 `BoundaryWalls` + trava anti-void.

## Checklist de Publicação no Roblox
1. No Roblox Studio, abra **Arquivo → Publicar na Roblox** (*File → Publish to Roblox*).
2. Em **Configurações do Jogo → Segurança**, ative **Habilitar Acesso do Studio a Serviços de API** (se quiser testar DataStore no Studio; em servidores publicados ele já funciona automaticamente!).

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr / **Drift no carro** • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • **`N`** (ou `TAB`) Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, grafo A*, velocidades rebalanceadas, spawns, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP, clima, física urbana suave, **42 carros IA dinâmicos**, NPCs R15, semáforos, quiosques e DataStore
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA (topo central, `[N] MAPA`, `PlayerList` desativado), câmera follow GTA, Drift `Shift`, minimapa giratório 2048px, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
