# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v29** (TeamCreate — pronta para publicação)

## Novidades da v29 (Centro Denso Alinhado às Ruas & Mapa no `[N]` sem Menu do Roblox)
- **Centro e ruas vazias densamente populados (`2.200` prédios alinhados)**:
  - **Passo 1 — Alinhamento ao longo das ruas**: `1.500` prédios posicionados colados nas duas margens das ruas reais, orientados pelo `CFrame` da via (com `SAT` 2D exato para zero sobreposição entre prédios).
  - **Passo 2 — Preenchimento de miolos de quarteirão**: `700` prédios no interior dos blocos urbanos (total **`2.200`** em `BldgFill_1..14`, sendo `620` torres de vidro e `1.580` prédios/sobrados paulistas).
  - **Centro (`r <= 1200`)**: saltou de `46` para **`475`** prédios novos (**`761`** no total com os originais!).
  - **Anel interno (`1200..2400`)**: saltou de `199` para **`942`** (**`1.350`** no total!).
  - **Bairros externos (`> 2400`)**: `705` → **`783`** (**`1.863`** no total!).
  - Total na cidade: **`3.974` prédios texturizados em 4 faces** (`1.774` originais OSM + `2.200` preenchimento HD) com **`0/2.200` sobreposições ao asfalto**, `25.687` `BaseParts` totais e apenas **`+0,9 MB`** de memória `Instances` (`123,1 MB`, `StreamingEnabled = true`).
- **Menu padrão do `TAB` (PlayerList do Roblox) desativado + tecla `[N]` para o Mapa**:
  - `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)` aplicado no startup com retry seguro.
  - Botão e barra de atalhos atualizados para **`[N] MAPA`** / **`N Mapa`**.
  - **`[N]`** abre o Mapa de Osasco como tecla principal, e **`[TAB]`** continua funcionando como atalho secundário sem abrir a lista de jogadores/dinheiro do Roblox!

## Novidades da v28 & v27
- **Cruzamentos limpos**: `0/686` calçadas, `0/300` meios-fios e `0/1.774` prédios originais invadindo o asfalto.
- **Faróis/lanternas sem quadrados flutuantes**: emissores sintéticos `hl`/`tl` com `Transparency = 1`.
- **HUD livre do Chat/TopBar**: `missionCard` no topo central, *toast* em `Y = 114` e `streetPlate` alargada para `316px`.
- **Direção suave GTA**: `7.225` degraus de colisão removidos, piso único contínuo, física arcade + **Drift no `[Shift]`**, câmera traseira suave, 4 `BoundaryWalls` + trava anti-void.

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr / **Drift no carro** • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • **`N`** (ou `TAB`) Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, grafo A*, spawns, rotas, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP, clima, física arcade GTA, saída limpa, anti-void, tráfego IA, NPCs R15, semáforos, quiosques e DataStore
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA (topo central, `[N] MAPA`, `PlayerList` desativado), câmera follow GTA, Drift `Shift`, minimapa giratório 2048px, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
