# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v31** (TeamCreate — pronta para publicação)

## Novidades da v31 (42 Carros IA Dinâmicos Estilo GTA na Rede Real de 470 Nós)
- **Trânsito vivo por toda a cidade**:
  - Upgrade de `12` carros em 4 loops distantes para **`42` veículos IA dinâmicos** percorrendo todo o grafo viário real de **470 nós** (`VW_Gol`, `Fiat_Palio`, `Sedan_Taxi`, `Fiat_Strada`, `Sedan_Urbano`, `Onibus_Osasco`, `Viatura_GCM`).
  - **Faixa da direita brasileira** (`+4.6` studs à direita do sentido da via) e pneus perfeitamente assentados no asfalto (**`Y = 0.26`**).
  - **Exclusão do Calçadão**: checagem de OBB contra os `15` trechos do Calçadão (`inCalcadao = 0`).
  - **Frenagem inteligente**: para em semáforos vermelhos, atrás de outros carros IA no mesmo sentido e diante de **veículos e pedestres jogadores**.
  - **Reciclagem dinâmica por proximidade**: carros muito longe (> `1.650` studs) reaparecem discretamente em vias entre `420..1.050` studs do jogador (nunca em cima de ninguém) — no teste ao vivo, **`42/42` em movimento** e **`24` carros circulando num raio de `1.100` studs do Largo de Osasco**!
  - Memória `Instances`: apenas **`+1,8 MB`** (`123,7` → `125,5 MB`, `StreamingEnabled = true`).

## Novidades da v30 (Asfalto HD Uniforme em 100% das Ruas & Cruzamentos)
- Aplicada a textura HD de asfalto (`rbxassetid://267978269`) em todos os **`2.347` trechos de ruas** e **`2.697` discos de cruzamento** → **`5.591 / 5.591`** uniformes (`0` novas `BaseParts`).

## Novidades da v29, v28 & v27
- **`2.200` prédios HD alinhados às ruas** (`3.974` prédios no total; Centro `46` → **`475`** novos / `761` totais; `0/2.200` sobreposições).
- **Menu padrão do `TAB` (`PlayerList`) desativado** e atalho principal do Mapa movido para **`[N]`** (`TAB` segue como atalho secundário sem abrir a lista do Roblox).
- **Cruzamentos limpos** (`0/686` calçadas, `0/300` meios-fios, `0/1.774` prédios originais invadindo pista), faróis/lanternas sem quadrados flutuantes e HUD livre do Chat/TopBar.
- **Direção suave GTA**: `7.225` degraus de colisão removidos, física arcade + **Drift no `[Shift]`**, câmera traseira suave, 4 `BoundaryWalls` + trava anti-void.

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr / **Drift no carro** • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • **`N`** (ou `TAB`) Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, grafo A*, spawns, rotas, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP, clima, física arcade GTA, **42 carros IA dinâmicos no grafo real**, NPCs R15, semáforos, quiosques e DataStore
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA (topo central, `[N] MAPA`, `PlayerList` desativado), câmera follow GTA, Drift `Shift`, minimapa giratório 2048px, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
