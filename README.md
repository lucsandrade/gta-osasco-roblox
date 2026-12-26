# GTA Osasco — Roblox Edition (Full HD RP • Launch Ready v33)

Versão **multiplayer Full HD / RP nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: **v33** (TeamCreate — pronta para publicação!)

## Novidades da v33 (Arborização, Contenção Urbana & Validação Completa do RP)
- **Natureza e mobiliário urbano brasileiro (`OsascoWorld.Props`)**:
  - **`250` árvores urbanas brasileiras** (`120` em praças/gramados + `130` ao longo das ruas): tropicais verdes, **Ipê-Amarelo**, **Ipê-Roxo/Rosa** e **Flamboyant** (3 `Parts` leves por árvore).
  - **`42` itens de mobiliário** (bancos de madeira e lixeiras urbanas) no Calçadão e praças dos pontos turísticos.
- **Contenção física contra carros fora da pista (`ContainmentBarriers`, `CanCollide = true`)**:
  - **`19` bloqueios viários de perímetro** com barreiras Jersey e placa **`OBRAS • VIA INTERDITADA`** nos fins de rua no limite do mapa.
  - **`95` terrenos vazios cercados** (`0` sobreposições com o asfalto): metade com **tapumes de obra** (`OBRA • ACESSO RESTRITO`) e metade com **mureta + gradil metálico**.
  - **`479` guardrails ao longo dos trilhos da CPTM** (`0` sobreposições — passagens de nível continuam 100% abertas).
  - **`20` balizadores amarelos (*bollards*)** nos acessos do Calçadão (pedestres passam livremente, carros são bloqueados).
- **6 correções e melhorias no Sistema de RP (validado ponta a ponta no Playtest!)**:
  1. **Veículos exclusivos por profissão**: `Táxi Osasco`, `Ônibus Linha 001` e `Viatura GCM` agora exigem a profissão ativa no servidor e cliente — na Garagem aparece o botão **`VIRAR <PROFISSÃO>`** para liberar em 1 clique!
  2. **Bônus de profissão nas missões (+25%)**: concluir missões compatíveis com sua profissão (ex.: *Entregador* em entregas, *Taxista* na corrida do Shopping, *GCM* na patrulha, *Empresário* na Vila Yara) paga **+25%** com aviso dedicado.
  3. **Anti-spam de missão**: cooldown de `8s` no servidor.
  4. **Spawn seguro de carros pessoais**: `spawnPersonalCar` testa **5 posições** contra prédios e contenções para nunca nascer preso dentro de muro/tapume.
  5. **Salvamento garantido no shutdown**: `game:BindToClose()` salva todos os jogadores online + limpeza completa em `PlayerRemoving`.
  6. **Cooldown de clima (`12s`) + aviso global**, **velocidades calibradas (`×1.45`) na Garagem** e feedback claro ao assumir profissão.
- **Memória no Playtest**: `Instances = 129,1 MB` • `BaseParts = 131,8 MB` (`30.018` peças totais, `StreamingEnabled = true`, `StreamingTargetRadius = 640`).

## Destaques Anteriores (v27–v32)
- **v32**: Mapa inteiro populado com **`6.174` prédios HD** + velocidades e física urbana rebalanceadas (`Gol ~78 km/h`, `GCM ~107 km/h`, `Ônibus ~66 km/h`).
- **v31**: **`42` carros IA dinâmicos** no grafo real de **470 nós** (faixa direita, Calçadão protegido, frenagem para semáforos/jogadores e reciclagem por proximidade).
- **v30**: Asfalto HD uniforme (`rbxassetid://267978269`) em **`5.591 / 5.591`** ruas e cruzamentos.
- **v29**: Menu padrão do `TAB` (`PlayerList`) desativado e Mapa movido para **`[N]`** (`TAB` segue como atalho secundário).
- **v28–v27**: Cruzamentos limpos, faróis sem quadrados flutuantes, HUD livre do Chat/TopBar, `7.225` degraus de colisão removidos, Drift no `[Shift]` e `BoundaryWalls`.

## Checklist de Publicação no Roblox
1. No Roblox Studio, abra **Arquivo → Publicar na Roblox** (*File → Publish to Roblox*).
2. Em **Configurações do Jogo → Segurança**, ative **Habilitar Acesso do Studio a Serviços de API** (se quiser testar o `DataStoreService` no Studio; em servidores publicados ele já funciona automaticamente).

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr / **Drift no carro** • `Espaço` pular/frear • `E` entrar/sair do carro • `V` câmera 1ª/3ª pessoa • `H` buzina • `G` sirene GCM / Garagem • `M` Celular RP • **`N`** (ou `TAB`) Mapa completo • `F` interagir (Dogão / Garagem / Prefeitura)
- **Mobile / Gamepad**: controles nativos do Roblox + toque no minimapa/botões

## Estrutura Rojo
- `default.project.json` — Manifesto Rojo mapeando `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Minimapa 2048px, 198 ruas reais, grafo A*, velocidades rebalanceadas, empregos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia RP completa, bônus de profissão, veículos por cargo, spawn seguro, `BindToClose`, **42 carros IA dinâmicos**, NPCs R15, semáforos e quiosques
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD AAA (topo central, `[N] MAPA`, `PlayerList` desativado), Garagem com `VIRAR <PROFISSÃO>`, minimapa giratório 2048px, GPS A* e Celular RP
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Créditos & Assets
- Dados geográficos reais: **© OpenStreetMap contributors** (ODbL)
- **Minimapa Real 2048×2048 px**: `rbxassetid://123703650076138`
- **Texturas HD (Image IDs)**: Fachada (`14844635151`), Torre de Vidro (`1020167485`), Asfalto (`267978269`), Calçadão (`10164445177`)
- **Veículos & Props**: Modelos gratuitos da Roblox Creator Store (sanitizados e sem scripts de terceiros)
