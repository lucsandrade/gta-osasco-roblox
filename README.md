# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v25** (TeamCreate — pronta para publicação)

## Correções & Polimento Final de QA (v25)
- **Todas as 2.909 ruas desenterradas**: removidos os **16 `BaseTile`** elevados (`topY = +2.20`) que cobriam a Av. dos Autonomistas, Catedral, Prefeitura e Shopping União. Reconstruída malha contínua de **35 `BaseTile`s** (`topY = 0.00`, cobrindo 100% da cidade sem nenhum buraco).
- **Proteção de limite do mapa & anti-void**: **4 paredes invisíveis sólidas** (`BoundaryWalls`) cercando toda a área urbana (`X ∈ [-3760..4960], Z ∈ [-2060..6460]`) + guarda de segurança no servidor que retorna jogadores/veículos para a via caso saiam do limite.
- **Veículos 100% alinhados e completos**:
  - **`Sedan_Taxi` desinvertido** (rotacionado 180° — faróis agora em `Z < 0`, `taxiHeadFwdDot = +6.96`).
  - **`VW_Gol` completo com 4 rodas** (clonadas as rodas `FL`, `RR`, `RL` simétricas com calotas para fora).
  - Todos os **7 templates** verificados com frente em `-Z`, traseira em `+Z`, saída limpa para a esquerda e `LinearVelocity.RelativeTo = World`.
  - **9 spawns alinhados em cima do asfalto** com **0 colisões**.
- **Ruas, Prédios, Props & Marcos**:
  - **0 props bloqueando ruas**, **0 dentro de prédios**, **0 flutuando** (83 realocados, 28 removidos, 35 assentados no chão).
  - **580 prédios externos texturizados** em 4 faces (total **1.843 prédios** com HD real).
  - **Catedral de Santo Antônio** (cúpula única, portal, vitral rosácea e escadaria encostados na nave), **Prefeitura** (fachada de vidro escuro + **Agência de Empregos RP** no `[F]`), **Shopping União** (teto moderno, faixa magenta e átrio escuro) e **Garagem do Largo** interativa (`[F]`).
- **Tráfego IA & Pedestres sem colisão**:
  - **4 rotas de trânsito IA** com **0 colisões** e ida-e-volta suave (*ping-pong*) + **12 carros IA** respeitando **24 semáforos**.
  - **5 caminhos de pedestres limpos** com **32 NPCs R15 animados**.
- **Minimapa Real 2048×2048 px + HUD AAA + Celular RP**:
  - Imagem vetorial real do OpenStreetMap (`rbxassetid://123703650076138`), minimapa circular giratório `CanvasGroup`, rota GPS A* 100% conectada (470 nós), **198/198 nomes reais de ruas**, **Mapa completo interativo (`[TAB]`)**, **Celular RP (`[M]`)** com 5 abas (*Jobs*, *Garagem*, *GPS*, *Missões*, *Clima*), **Dogão consumível (`[F]`)**, velocímetro digital e áudio moderno.

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • `TAB` Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo (v7)
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, grafo A*, 9 spawns no asfalto, rotas limpas, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP, clima dinâmico, veículos, saída limpa, anti-void, tráfego ping-pong, NPCs R15, semáforos, quiosques e DataStore
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA, minimapa giratório 2048px, mapa `[TAB]`, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
