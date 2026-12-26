# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready v36)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v36** (TeamCreate — pronta para publicação!)

## Novidades da v36 (Ponte Metálica Monumental Persistent & Sistema de Áudio Completo)
- **Ponte Metálica de Osasco (Viaduto Dr. Reynaldo de Oliveira) remodelada e sempre visível**:
  - **`ModelStreamingMode.Persistent`** nos 3 viadutos (`PonteMetalicaOsasco`, `ViadutoDonaIgnesColino`, `ViadutoGuerinoSpitaleti`) — aparecem no horizonte mesmo de longe com `StreamingEnabled = true`.
  - **Arcos metálicos treliçados estilo Warren** (`480` studs de vão, pico **`Y = 118,5`**!), cordas duplas em prata + azul-royal de Osasco, diagonais em triângulo, fita LED branca-azul no topo, cabos verticais, travamentos superiores livres para ônibus, pórticos verdes nas **duas entradas** e marcador `★ PONTE METÁLICA DE OSASCO` no topo.
- **Sistema de Áudio Completo (6 canais verificados ao vivo, `loaded = true`, `0` erros)**:
  - **Ambiente urbano de trânsito**: `rbxassetid://9112822695` (`42.01s`, loop contínuo, `vol = 0.22`).
  - **Motor dinâmico por velocidade**: `rbxassetid://80317022777602` (`9.17s`, loop contínuo — volume `0.18..0.40` e pitch `0.72..1.77` ao dirigir).
  - **Derrapagem / Drift (`[Shift]`)**: `rbxassetid://9119186275` (`11.33s`, loop contínuo — entra suavemente ao derrapar).
  - **Buzina (`[H]`)**: `rbxassetid://127513531122725` (`1.00s`, local + som 3D no servidor para outros jogadores ouvirem).
  - **Sirene 3D da GCM (`[G]`)**: `rbxassetid://9117810961` (loop 3D acoplado à Viatura GCM, liga/desliga no `[G]`).
  - **Som de dinheiro / recompensa**: `rbxassetid://70423542537419` (`0.77s`, toca em missões concluídas, salário RP, compras e ativações de profissão).
- **Memória no Playtest**: `Instances = 130,1 MB` (`StreamingEnabled = true`, `StreamingTargetRadius = 640`).

## Destaques Anteriores (v27–v35)
- **v35/v34**: 3 viadutos reais 3D dirigíveis, `Trevo da Prefeitura`, `SuperShopping Osasco`, `Faculdade de Osasco`, `Terminal Vila Yara`, **11 marcos** no GPS e física 3D de subida/descida de rampas (`Y=3.5 → 23.2`).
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
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP completa, **física 3D de rampas**, buzina/sirene 3D, **42 carros IA dinâmicos**, NPCs R15, semáforos e `BindToClose`
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA (`X/11 Marcos`, `[N] MAPA`, `PlayerList` desativado), **sistema de áudio 5 canais**, minimapa giratório 2048px, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Áudio Oficial/Verificado**: Ambiente (`9112822695`), Motor (`80317022777602`), Drift (`9119186275`), Buzina (`127513531122725`), Sirene GCM (`9117810961`), Recompensa (`70423542537419`)
