# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v28** (TeamCreate — pronta para publicação)

## Novidades da v28 (Cruzamentos Limpos, +950 Prédios HD & Polimento Visual)
- **Cruzamentos e ruas 100% limpos (0 sobreposições)**:
  - `303` calçadas e `134` meios-fios que cortavam avenidas/cruzamentos (como Av. dos Autonomistas) foram aparados ou removidos → **`0/686` calçadas** e **`0/300` meios-fios** sobrepostos ao asfalto.
  - `69` prédios (e `109` peças de fachada/toldo/telhado associadas) que invadiam o asfalto no nível do chão (`Y=0.3`) foram removidos → **`0/1.774` prédios** invadindo pistas.
- **Cidade populada (+950 prédios Full HD leves)**:
  - Áreas cinzas vazias preenchidas com **`950` novos edifícios** (`343` torres de vidro em Autonomistas/Vila Yara + `607` prédios/sobrados paulistas nos bairros vizinhos) em `BldgFill_1..6`, usando apenas **1 `Part` + 4 `Textures`** por prédio.
  - Com a limpeza das peças duplicadas, o total de `BaseParts` em `OsascoWorld` subiu apenas de `24.053` para **`24.437` (+1,6%)**, mantendo **`StreamingEnabled = true`** e apenas **`+2,2 MB`** de uso de memória `Instances` (`122,2 MB`) — **`0/950` sobreposições** com o asfalto.
- **Faróis e lanternas sem quadrados flutuantes**:
  - Os blocos emissores sintéticos `hl` e `tl` nos carros ficaram invisíveis (`Transparency = 1`), mantendo os `SpotLight`s reais iluminando à noite sem quadrados brancos/vermelhos sob o para-choque do VW Gol e demais veículos.
- **HUD livre do Chat/TopBar & nomes longos sem corte**:
  - Cartão de missão movido para o **topo central** (`0.5, -152, 0, 14`), fora do alcance do banner de tradução do Chat e dos ícones nativos do Roblox.
  - Notificação *toast* desce logo abaixo do cartão (`Y = 114`).
  - Placa da rua (`streetPlate`) alargada de `250px` para **`316px`** para exibir nomes longos (ex.: *Rua Casemiro José Marques de Abreu • Bela Vista*) sem truncar.

## Novidades da v27 (Direção Suave GTA & Zero Travamento)
- **7.225 degraus de colisão eliminados** (`CanCollide = false` em todas as camadas planas), deslizando em um piso único contínuo (`35 BaseTiles` em `topY = 0.00`).
- **Física Arcade GTA + Drift (`[Shift]`) + câmera traseira suave**, suspensão dinâmica (`roll/pitch`), saída limpa pela esquerda e 4 `BoundaryWalls` + trava anti-void.

## Demais Recursos
- **2.909 ruas reais**, **2.724 prédios texturizados em 4 faces** (`1.774` originais OSM + `950` preenchimento urbano HD).
- **7 veículos Full HD alinhados a `-Z`**, **9 spawns no asfalto**, **32 pedestres R15 animados**, **12 carros IA** em 4 rotas sem colisão, **24 semáforos funcionais**.
- **Minimapa real 2048×2048 px** (`rbxassetid://123703650076138`) em `CanvasGroup`, **Mapa Interativo (`[TAB]`)**, **GPS A*** 100% conectado, **198/198 nomes reais de ruas**, **Celular RP (`[M]`)**, quiosques interativos (**Garagem Largo**, **Dogão**, **Prefeitura**) e `DataStoreService` com `pcall`.

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr / **Drift no carro** • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • `TAB` Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, grafo A*, spawns, rotas, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP, clima, física arcade GTA, saída limpa, anti-void, tráfego IA, NPCs R15, semáforos, quiosques e DataStore
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA (topo central), câmera follow GTA, Drift `Shift`, minimapa giratório 2048px, mapa `[TAB]`, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
