# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v30** (TeamCreate — pronta para publicação)

## Novidades da v30 (Asfalto HD Uniforme em 100% das Ruas & Cruzamentos)
- **Fim das ruas cinza lisas**:
  - Aplicada a textura HD de asfalto (`rbxassetid://267978269`, `18×18`, transparência `0.28`, cor `46, 50, 58`) em todos os **`2.347` trechos de ruas secundárias** (face `Top`) e **`2.697` discos de cruzamento** (face `Right`) que ainda estavam sem textura.
  - Agora **`5.591 / 5.591`** ruas, avenidas e cruzamentos exibem o mesmo asfalto HD uniforme (`0` sem textura).
  - **`0` novas `BaseParts`** (`25.687` inalterado), `BaseParts` em memória inalterado (`107,8 MB`) e apenas **`+0,6 MB`** de `Instances` (`123,7 MB`, `StreamingEnabled = true`).

## Novidades da v29 (Centro Denso Alinhado às Ruas & Mapa no `[N]` sem Menu do Roblox)
- **`2.200` prédios HD alinhados às ruas** (`1.500` nas margens + `700` no miolo dos quarteirões; **`3.974` prédios** no total com os originais OSM, `0/2.200` sobreposições ao asfalto).
- **Centro (`r <= 1200`)**: `46` → **`475`** novos (**`761`** no total).
- **Anel interno (`1200..2400`)**: `199` → **`942`** (**`1.350`** no total).
- **Menu padrão do `TAB` (`PlayerList`) desativado** com `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)` e atalho principal do Mapa movido para **`[N]`** (`TAB` segue como atalho secundário sem abrir a lista do Roblox).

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
