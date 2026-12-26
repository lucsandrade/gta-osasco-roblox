# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v27** (TeamCreate — pronta para publicação)

## Novidades da v27 (Direção Suave GTA & Zero Travamento!)
- **7.225 degraus de colisão eliminados (fim do bug da área cinza!)**:
  - Todas as camadas planas (`7.091` partes de asfalto/calçadas/meio-fio/trilhos/cilindros de cruzamento, `128` gramados/overlays e `6` lajes de praça) passaram para `CanCollide = false`.
  - O carro agora desliza em **um único piso plano contínuo** (`35 BaseTiles` em `topY = 0.00`) — zero engasgos ao entrar na área cinza, cruzar calçadas ou atravessar trilhos da CPTM!
- **Física Arcade GTA + Drift (`[Shift]`) + Câmera Suave**:
  - Chassi sem atrito (`Friction = 0`) e pneus assentados visualmente no topo do asfalto (`+0.26`).
  - Arrancada ágil (`56 * accel`), frenagem forte (`112`), ré controlada (`-0.42 * maxSpeed`), direção sensível à velocidade, **Drift/Freio de mão no `LeftShift`** (+45% de agilidade nas curvas + selo `DRIFT!` no velocímetro).
  - **Suspensão dinâmica (roll/pitch)** nas curvas e freadas, amortecimento anti-jitter ao raspar em paredes e **câmera traseira suave automática** estilo GTA quando dirigindo.
- **HUD livre do TopBar do Roblox**:
  - Cartão de missão reposicionado abaixo dos ícones nativos do Roblox (`Y = 68`), barra superior direita alinhada (`Y = 62`) e chip `Shift Drift` adicionado à barra de atalhos.
- **Console limpo**: removido ID de som de motor inválido (`9114074840`) → **0 erros de script**.

## Demais Recursos (v25+)
- **2.909 ruas reais**, **1.843 prédios texturizados em 4 faces**, **4 paredes invisíveis (`BoundaryWalls`)** + trava anti-void no servidor.
- **7 veículos Full HD alinhados a `-Z`** (`Sedan_Taxi` desinvertido, `VW_Gol` completo com 4 rodas), **9 spawns no asfalto** (0 colisões), **saída limpa pela esquerda**.
- **32 pedestres R15 animados**, **12 carros IA** em **4 rotas sem colisão** (*ping-pong*), **24 semáforos funcionais**.
- **Minimapa real 2048×2048 px** (`rbxassetid://123703650076138`) em `CanvasGroup`, **Mapa Interativo (`[TAB]`)**, **GPS A*** 100% conectado, **198/198 nomes reais de ruas**, **Celular RP (`[M]`)** com 5 abas, quiosques interativos (**Garagem Largo**, **Dogão**, **Prefeitura**) e `DataStoreService` com `pcall`.

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr / **Drift no carro** • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • `TAB` Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo (v7)
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, grafo A*, spawns, rotas, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP, clima, física arcade GTA, saída limpa, anti-void, tráfego IA, NPCs R15, semáforos, quiosques e DataStore
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA, câmera follow GTA, Drift `Shift`, minimapa giratório 2048px, mapa `[TAB]`, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
