# GTA Osasco — Roblox Edition (Full HD RP • Launch Final v38)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v38** (TeamCreate — pronta para publicação!)

## Novidades da v38 (Colisão Sólida entre Carros & Trânsito IA sem Atravessar Obstáculos)
- **Fim do "efeito fantasma" nos 42 carros IA (`TrafficHitbox`)**:
  - Cada um dos `42` veículos IA agora possui uma hitbox sólida invisível sem atrito (**`CanCollide = true`, `Transparency = 1`**).
  - **Teste real de colisão ao vivo**: carro de teste lançado a `45` studs/s parou exatamente no para-choque (**`finalD = 12.3 == minCenterD = 12.3`**, `passedThrough = false`)!
- **Trânsito IA livre de obstáculos (`clipping = 0/42`)**:
  - Praça de pedestres do **Largo de Osasco** excluída da rota de carros (além do Calçadão).
  - **Filtro geométrico de arestas na inicialização**: remove automaticamente qualquer trecho bloqueado por prédios, quiosques, árvores ou contenções sólidas.
  - **Faixa da direita ajustada (`4.6 → 2.6` studs)** para permanecer sempre dentro do asfalto.
  - **Raycast duplo frontal ao vivo (20Hz/carro)** com `RespectCanCollide = true` + frenagem próxima diante de jogadores/carros + recuperação automática se ficar bloqueado (`> 3.5s`).
- **Validação ao vivo**: `Traffic = 42` • `hbOk = 42/42` • `moved = 38/42` • **`clipping = 0`** • `Inst = 130,9 MB` • `0` erros de script!

## Destaques Anteriores (v27–v37)
- **v37**: Câmera GTA dedicada **`Scriptable`** sem tremida (`maxPosDelta = 0.0000`, `maxRotDeg = 0.0000`), FOV suave a 60fps e raycast de rampa limpo (`RespectCanCollide = true`).
- **v36**: **Ponte Metálica de Osasco** monumental (`peak Y = 118,5`, `Persistent`) + **sistema completo de áudio 6 canais** (ambiente urbano, motor dinâmico, drift, buzina, sirene GCM 3D e som de recompensa).
- **v35/v34**: 3 viadutos reais 3D dirigíveis, `Trevo da Prefeitura`, `SuperShopping Osasco`, `Faculdade de Osasco`, `Terminal Vila Yara`, **11 marcos** no GPS e física 3D de rampas.
- **v33**: `250` árvores urbanas brasileiras, `42` móveis urbanos, `613` contenções físicas (tapumes/guardrails CPTM/balizadores no Calçadão) e validação completa do RP.
- **v32**: Mapa inteiro populado com **`6.174` prédios HD** + velocidades urbanas rebalanceadas (`Gol ~78 km/h`, `GCM ~107 km/h`, `Ônibus ~66 km/h`).
- **v31–v27**: **`42` carros IA dinâmicos**, asfalto HD uniforme (`5.591 / 5.591`), `PlayerList` do `TAB` desativado, Mapa em **`[N]`**, cruzamentos limpos, piso único contínuo, Drift `[Shift]` e `BoundaryWalls`.

## Checklist de Publicação no Roblox
1. No Roblox Studio, abra **Arquivo → Publicar na Roblox** (*File → Publish to Roblox*).
2. Em **Configurações do Jogo → Segurança**, ative **Habilitar Acesso do Studio a Serviços de API** (opcional para testar o `DataStoreService` no Studio; em servidores publicados ele já funciona automaticamente).

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr / **Drift no carro** • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • **`N`** (ou `TAB`) Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, **11 marcos**, grafo A*, velocidades rebalanceadas, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP completa, física 3D de rampas, buzina/sirene 3D, **42 carros IA sólidos sem clipping**, NPCs R15, semáforos e `BindToClose`
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA (`X/11 Marcos`, `[N] MAPA`, `PlayerList` desativado), câmera GTA `Scriptable`, áudio 5 canais, minimapa giratório 2048px, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Áudio Oficial/Verificado**: Ambiente (`9112822695`), Motor (`80317022777602`), Drift (`9119186275`), Buzina (`127513531122725`), Sirene GCM (`9117810961`), Recompensa (`70423542537419`)
