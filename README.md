# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready v37)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v37** (TeamCreate — pronta para publicação!)

## Novidades da v37 (Fim da Tremida de Câmera ao Dirigir!)
- **Câmera GTA dedicada sem conflito (`OsascoDriveCam`)**:
  - Substituído o override que brigava com o controlador padrão `CameraType.Custom` do Roblox por uma câmera orbital **`CameraType.Scriptable`** vinculada em `RenderPriority.Camera + 1`.
  - Suavização exponencial independente de FPS, rotação livre com botão direito/toque, zoom com rodinha do mouse, raycast anticolisão em paredes e restauração automática para `CameraType.Custom` ao sair do carro ou alternar para 1ª pessoa (`[V]`).
  - **FOV suave a 60fps** (antes variava em degraus a 5Hz).
- **Raycast de rampa limpo em `OsascoServer`**:
  - Adicionado `RespectCanCollide = true` para ignorar faixas/camadas visuais e ler apenas pisos físicos reais (`BaseTile` e `BridgeDeck`), com zona morta plana (`< 0.02 rad → 0`).
- **Validação ao vivo**: `seated = Scriptable`, `20 frames maxPosDelta = 0.0000`, `maxRotDeg = 0.0000`, `restored = Custom`, `0` erros de script!

## Destaques Anteriores (v27–v36)
- **v36**: **Ponte Metálica de Osasco** monumental em arcos treliçados Warren (`peak Y = 118,5`, `Persistent`) + **sistema completo de áudio 6 canais** (ambiente urbano, motor dinâmico, drift, buzina, sirene GCM 3D e som de recompensa/dinheiro).
- **v35/v34**: 3 viadutos reais 3D dirigíveis, `Trevo da Prefeitura`, `SuperShopping Osasco`, `Faculdade de Osasco`, `Terminal Vila Yara`, **11 marcos** no GPS e física 3D de rampas.
- **v33**: `250` árvores urbanas brasileiras, `42` móveis urbanos, `613` contenções físicas (tapumes/guardrails CPTM/balizadores no Calçadão) e validação completa do RP.
- **v32**: Mapa inteiro populado com **`6.174` prédios HD** + velocidades urbanas rebalanceadas (`Gol ~78 km/h`, `GCM ~107 km/h`, `Ônibus ~66 km/h`).
- **v31**: **`42` carros IA dinâmicos** no grafo real de **470 nós**.
- **v30**: Asfalto HD uniforme em **`5.591 / 5.591`** ruas e cruzamentos.
- **v29–v27**: `PlayerList` do `TAB` desativado, Mapa em **`[N]`**, cruzamentos limpos, HUD topo central, piso único contínuo, Drift `[Shift]` e `BoundaryWalls`.

## Checklist de Publicação no Roblox
1. No Roblox Studio, abra **Arquivo → Publicar na Roblox** (*File → Publish to Roblox*).
2. Em **Configurações do Jogo → Segurança**, ative **Habilitar Acesso do Studio a Serviços de API** (opcional para testar o `DataStoreService` no Studio; em servidores publicados ele já funciona automaticamente).

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr / **Drift no carro** • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • **`N`** (ou `TAB`) Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, **11 marcos**, grafo A*, velocidades rebalanceadas, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP completa, **física 3D de rampas limpa**, buzina/sirene 3D, **42 carros IA dinâmicos**, NPCs R15, semáforos e `BindToClose`
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA (`X/11 Marcos`, `[N] MAPA`, `PlayerList` desativado), **câmera GTA `Scriptable` sem tremida**, áudio 5 canais, minimapa giratório 2048px, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Áudio Oficial/Verificado**: Ambiente (`9112822695`), Motor (`80317022777602`), Drift (`9119186275`), Buzina (`127513531122725`), Sirene GCM (`9117810961`), Recompensa (`70423542537419`)
