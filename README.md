# GTA Osasco — Roblox Edition (Full HD RP)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v22** (TeamCreate)

## Principais Recursos Full HD (v22)
- **Minimapa real 2048×2048 px + Mapa Interativo (`[TAB]`)**:
  - Imagem vetorial de alta definição gerada a partir do `osasco-map.json` real (`rbxassetid://123703650076138`) com **todas as 880 ruas reais**, **1.850 prédios**, **64 parques** e **linha férrea CPTM L8/L9**!
  - **Minimapa circular giratório** em `CanvasGroup` (recorte perfeito!), bússola `N`, **7 blips dos marcos**, barra dupla **Vida + Stamina** e **rota GPS dourada/azul calculada via A*** em um grafo 100% conectado (**470 nós** ligando todos os marcos pelas ruas reais!).
  - **Mapa interativo em tela cheia (`[TAB]` ou clique no minimapa)**: clique em qualquer marco ou em qualquer rua para traçar a rota GPS na hora!
- **Ambientação Dia Claro Brasileiro (zero "amarelão")**:
  - Céu azul limpo com nuvens volumétricas brancas, `ClockTime = 13.8`, latitude real de Osasco (`-23.53°`), `TintColor` neutro `(255,255,255)`, asfalto escuro contrastado, parques verde vivo e **diversidade arquitetônica** nos **1.843 prédios** (**1.729** comerciais/residenciais com paleta variada + **114** torres espelhadas de vidro).
  - **198/198 nomes reais de ruas** do OpenStreetMap na pílula de localização (sem *"Rua Local"*).
  - Seletor dinâmico de clima no **Celular RP**: *Dia Claro*, *Manhã Clara*, *Pôr do Sol SA* e *Noite em Osasco* (acendendo faróis e **871 vitrines**).
- **Marcos icônicos de Osasco**:
  - Largo de Osasco (arco do Calçadão, chafariz de mármore em 2 níveis com água, **Barraca do Dogão**, **Garagem & Celular RP** dupla-face, banca de jornal e palmeiras em canteiros)
  - Estação Osasco CPTM (L8/L9), **Catedral de Santo Antônio** (cúpula e cruz dourada iluminada), Prefeitura de Osasco e **Shopping União** (átrio de vidro e letreiro).
- **HUD AAA GTA RP**:
  - Cartão de missão em vidro fosco com barra dourada, chips de distância e recompensa; dock superior direito (`R$`, relógio, profissão, `[TAB] Mapa`, `[M] Celular RP`); **velocímetro digital `KM/H`** com marcha e barra de velocidade; barra de atalhos em estilo *keycap*; **Celular RP** animado com 5 abas (*Jobs*, *Garagem*, *GPS*, *Missões*, *Clima*).
- **Veículos, Trânsito & NPCs**:
  - **7 veículos 3D dirigíveis** (`VW Gol Mi 1997`, `Fiat Palio Weekend`, `Fiat Strada Nova`, `Sedan Executivo`, `Táxi Osasco`, `Viatura GCM Osasco` com sirene `G`, `Ônibus Linha 001`) com 9 spawns sem colisão.
  - **32 pedestres R15 animados** + **12 carros de tráfego IA** obedecendo aos **24 semáforos funcionais**.
  - `leaderstats`, nametags RP, salário automático (60s), **Dogão consumível** (`[F]`), `AudioPlayer → Wire → AudioDeviceOutput` e `DataStoreService` protegido com `pcall`.

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • `TAB` Mapa completo • `F` comprar Dogão
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo (v7)
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Asset ID do minimapa 2048px, 198 ruas reais, grafo A* conectado, veículos, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP, clima dinâmico, veículos, IA de trânsito, NPCs R15, semáforos e DataStore
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA, minimapa giratório 2048px, mapa interativo `[TAB]`, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138` (gerado a partir do OpenStreetMap de Osasco)
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
