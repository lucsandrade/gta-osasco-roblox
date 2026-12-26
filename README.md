# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready v34)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v35** (TeamCreate — pronta para publicação!)

## Novidades da v34 (Pontes Reais 3D, Marcos da Autonomistas/Vila Yara & Física de Rampa)
- **3 Viadutos/Pontes reais dirigíveis em 3D (`OsascoWorld.Landmarks.OsascoBridges`)**:
  1. **Ponte Metálica — Viaduto Dr. Reynaldo de Oliveira** (`597,3377 → 1736,3775`, `deckY=22`, `269 BaseParts`): **dois arcos metálicos parabólicos** (`Y=80` no pico) com nervuras azuis de Osasco, cabos verticais de suspensão, travamentos superiores com altura livre para ônibus, asfalto HD, guardrails, iluminação e pórtico verde.
  2. **Viaduto Dona Ignês Colino** (`637,-421 → 828,914`, `deckY=20`, `104 BaseParts`, `8` pilares livres da CPTM).
  3. **Viaduto Guerino Spitaleti** (`732,-409 → 899,895`, `deckY=20`, `97 BaseParts`, `3` pilares livres da CPTM).
- **4 Novos Marcos Icônicos no eixo Prefeitura / Autonomistas / Vila Yara**:
  - **Trevo da Prefeitura** (`882, 3780`): pórtico viário verde `← CENTRO / CALÇADÃO • ↑ AUTONOMISTAS / VILA YARA • → PREFEITURA` + totem cívico `BEM-VINDO A OSASCO`.
  - **SuperShopping Osasco** (`1616, 2536`): shopping moderno com átrio de vidro, marquise laranja e letreiro neon.
  - **Faculdade de Osasco — Campus Autonomistas** (`1526, 2976`): blocos acadêmicos, biblioteca de vidro e pátio arborizado.
  - **Terminal Vila Yara** (`4060, 4460`): cobertura metálica com treliças, plataformas A/B (`Linha 001 Osasco` e `Vila Yara / SP`) e bancos.
- **11 Marcos descobríveis (+R$ 50 cada) no GPS e na HUD** (`Cidadão • X/11 Marcos` dinâmico).
- **Física 3D de subida/descida de rampas**: raycast de inclinação (`slopePitch`) em `OsascoServer` faz o carro inclinar suavemente ao subir e descer viadutos sem engasgar.
  - **Teste ao vivo na Ponte Metálica**: subiu liso até o tabuleiro elevado — `t1s:Y=3.5 → t2s:Y=7.3 → t3s:Y=11.1 → t4s:Y=14.8 → t5s:Y=18.6 → t6s:Y=22.4 → t7s:Y=23.2`!
- **Memória no Playtest**: `Instances = 129,3 MB` (**+0,2 MB**) • `BaseParts = 132,6 MB` (`StreamingEnabled = true`, `StreamingTargetRadius = 640`).

## Destaques Anteriores (v27–v33)
- **v33**: `250` árvores urbanas brasileiras (Ipê-Amarelo, Ipê-Roxo/Rosa, Flamboyant), `42` móveis urbanos, `613` contenções físicas (`19` bloqueios de obra, `95` lotes cercados/tapumes, `479` guardrails CPTM, `20` balizadores no Calçadão) e validação completa do RP (veículos por profissão + `VIRAR <PROFISSÃO>`, bônus +25%, anti-spam, spawn seguro, `BindToClose`).
- **v32**: Mapa inteiro populado com **`6.174` prédios HD** + velocidades urbanas rebalanceadas (`Gol ~78 km/h`, `GCM ~107 km/h`, `Ônibus ~66 km/h`).
- **v31**: **`42` carros IA dinâmicos** no grafo real de **470 nós** (faixa direita, Calçadão protegido, reciclagem por proximidade).
- **v30**: Asfalto HD uniforme em **`5.591 / 5.591`** ruas e cruzamentos.
- **v29–v27**: `PlayerList` do `TAB` desativado, Mapa em **`[N]`**, cruzamentos limpos, HUD topo central, piso único contínuo, Drift `[Shift]` e `BoundaryWalls`.

## Checklist de Publicação no Roblox
1. No Roblox Studio, abra **Arquivo → Publicar na Roblox** (*File → Publish to Roblox*).
2. Em **Configurações do Jogo → Segurança**, ative **Habilitar Acesso do Studio a Serviços de API** (se quiser testar o `DataStoreService` no Studio; nos servidores publicados ele já funciona automaticamente).

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr / **Drift no carro** • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • **`N`** (ou `TAB`) Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, **11 marcos**, grafo A*, velocidades rebalanceadas, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP completa, **física 3D de rampas**, bônus de profissão, veículos por cargo, **42 carros IA dinâmicos**, NPCs R15, semáforos e `BindToClose`
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA (`X/11 Marcos`, `[N] MAPA`, `PlayerList` desativado), Garagem `VIRAR <PROFISSÃO>`, minimapa giratório 2048px, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
