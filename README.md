# GTA Osasco — Roblox Edition (Full HD RP)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v18** (TeamCreate)

## Principais Recursos Full HD (estilo GTA San Andreas RP)
- **Mapa 100% real do OpenStreetMap (escala 3 studs/metro)**:
  - **2.909 segmentos de ruas reais**, 160 faixas de pedestre, 550 segmentos de trilhos/plataformas da **CPTM (Linhas 8 e 9)** e **24 semáforos funcionais** com ciclo sincronizado
  - **1.843 prédios** orientados via *Minimum-Area OBB* (sem invadir o Largo ou a Estação!), **871 vitrines reflexivas** (`Glass` / `NightWindow`), **175 letreiros comerciais** frente e verso (`SUA LOJA AQUI`, `CARREFOUR`, `CASAS BAHIA`, `CAEDU`, `DROGARIA SÃO PAULO`, `START VEÍCULOS`, `BELLA VITA`, `SEU MÁRIO BARBEARIA`, etc.)
  - **5.615 texturas HD reais** (Image Asset IDs resolvidos dos Decals originais: fachada multi-andar, torre de vidro, asfalto realista e pedra portuguesa do Calçadão)
- **Marcos icônicos de Osasco**:
  - Largo de Osasco (arco do Calçadão, chafariz de mármore em 2 níveis com jato d'água, **Barraca do Dogão de Osasco**, **Garagem & Celular RP** dupla-face, banca de jornal e palmeiras em canteiros circulares)
  - Estação Osasco CPTM (L8/L9), Catedral de Santo Antônio, Prefeitura de Osasco e Shopping União
- **7 veículos 3D dirigíveis** (Creator Store gratuitos, sanitizados e alinhados a `-Z`):
  - `VW Gol Mi 1997`, `Fiat Palio Weekend`, `Fiat Strada Nova`, `Sedan Executivo`, `Táxi Osasco`, `Viatura GCM Osasco` (com sirene `G`!) e `Ônibus Linha 001`
  - 9 spawns verificados sem sobreposição, faróis automáticos à noite, luzes de freio, buzina (`H`), `ProximityPrompt` (`E`) e física estável sem capotar
- **Cidade viva (Zero Lag)**:
  - **32 pedestres R15 animados** caminhando pelas calçadas (com animação oficial `507777826` e cabelos/bonés variados)
  - **12 carros de tráfego IA** circulando pelas avenidas reais e **parando no sinal vermelho**
  - Ciclo **Dia / Pôr do Sol GTA SA / Noite** ligando faróis e iluminando as 871 vitrines
- **HUD GTA San Andreas & Minimapa Circular Real**:
  - **Minimapa circular giratório** em `CanvasGroup` (recorte perfeito!) desenhando ruas reais do OSM, parques verdes, linha férrea CPTM, blips dos 7 marcos, bússola `N` e **rota GPS dourada calculada via A***!
  - Pílula de rua/bairro atual, velocímetro `KM/H` dinâmico, cartão de missão, marcador 3D pulsante e áudio moderno via `AudioPlayer → Wire → AudioDeviceOutput`
- **Sistemas RP completos**:
  - **Celular RP / Garagem (`[M]` / `[G]`)**: 6 empregos (`Cidadão`, `Entregador`, `Taxista`, `Motorista`, `GCM`, `Empresário`) com salário automático a cada 60s, compra/entrega de carros, GPS para os 7 marcos, seletor de missões e troca de clima (*Manhã / Pôr do Sol SA / Noite*)
  - **6 missões osasquenses** + descoberta de 7 marcos (+R$ 50 cada) + **Dogão de Osasco** consumível (+45 vida)
  - `leaderstats` (`Dinheiro`, `Profissão`, `Missões`), nametags RP sobre a cabeça e persistência `DataStoreService` protegida com `pcall`

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM (no carro) ou Garagem (a pé) • `M` Celular RP • `F` comprar Dogão
- **Mobile / Gamepad**: controles nativos do Roblox + botões de toque

## Estrutura Rojo (v7)
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Dados reais do OSM, minimapa, grafo A*, veículos, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP, veículos, IA de trânsito, NPCs R15, semáforos, ciclo dia/noite e DataStore
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD GTA SA, minimapa circular giratório (`CanvasGroup`), GPS A*, Celular RP e áudio moderno
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets Gratuitos (Creator Store / OpenStreetMap)
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Sky**: Sunset Sky 2 (`15502909197`)
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
