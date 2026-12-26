# GTA Osasco — Roblox Edition

Versão **multiplayer nativa no Roblox Studio** do projeto **GTA Osasco**, construída em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`: 880 ruas, 1.850 prédios, cruzamentos, trilhos da CPTM e os 7 marcos icônicos).

## Arquitetura Planejada (Luau)
- `data/osasco-map.json` — Mapa real pré-processado do miolo de Osasco (Estação CPTM, Largo de Osasco, Calçadão / Rua Antônio Agú, Av. dos Autonomistas, Catedral de Santo Antônio, Prefeitura e Shopping União)
- `src/ReplicatedStorage/` — Módulos compartilhados, definições de missões e tipos
- `src/ServerScriptService/` — Gerador do mapa real de Osasco no Workspace, veículos multiplayer, trânsito, economia e missões
- `src/StarterPlayerScripts/` — HUD minimalista, minimapa circular real, câmera e controles mobile/PC

## Direção Visual
- Iluminação inspirada em **GTA San Andreas** (`Future` + `Atmosphere` quente + `Bloom` suave + ciclo dia/noite)
- Detalhes urbanos brasileiros: pedra portuguesa no Calçadão, placas azuis com nomes reais das ruas, postes com fios suspensos, palmeiras e semáforos

## Atribuição
Dados geográficos reais: **© OpenStreetMap contributors** (ODbL).
