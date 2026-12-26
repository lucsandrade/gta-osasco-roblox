# GTA Osasco — Roblox Edition

Versão **multiplayer nativa no Roblox Studio** do projeto **GTA Osasco**, mantida em paralelo à versão Web ([lucsandrade/gta-osasco](https://github.com/lucsandrade/gta-osasco) • https://gta-osasco.vercel.app).

Ambas as versões compartilham o mesmo traçado real de **Osasco (SP)** extraído do OpenStreetMap (`data/osasco-map.json`).

## Place no Roblox Studio
- **Nome**: `GTA-Osasco-Roblox`
- **Place ID**: `114271223033466`
- **Universe ID**: `10794797128`
- **Versão salva na nuvem**: v8 (TeamCreate)

## O que está construído no mapa real (escala 3 studs/metro)
- **848 segmentos de ruas reais** + rede ferroviária da **CPTM (Linhas 8 e 9)**, calçadas, meio-fio azul/amarelo e pedra portuguesa no **Calçadão (Rua Antônio Agú)**
- **1.150 prédios** (reais do OSM + preenchimento comercial fechado) com vitrines, toldos, caixas d'água paulistas, faixas de janelas reflexivas e **90+ letreiros brasileiros** frente e verso (`SUA LOJA AQUI`, `CARREFOUR`, `CASAS BAHIA`, `CAEDU`, `START VEÍCULOS`, `DROGARIA SÃO PAULO`, etc.)
- **5 marcos icônicos customizados**: Largo de Osasco (arco do Calçadão), Estação Osasco CPTM (com trem estacionado e passarela), Catedral de Santo Antônio, Prefeitura de Osasco e Shopping União
- **165 postes de concreto** com fiação suspensa (`Beam`) e iluminação pública noturna automática, **64 praças/parques**, palmeiras e **24 placas azuis de esquina**
- **Iluminação Golden Hour inspirada em GTA San Andreas** (`Atmosphere`, `BloomEffect`, `SunRaysEffect`, `ColorCorrectionEffect`, `Clouds` e `OsascoSky`)

## Gameplay Multiplayer (Luau)
- **Veículos dirigíveis** (`hatch`, `taxi`, `sedan`, `pickup` e ônibus municipal), buzina, faróis e botão **"Chamar Carro Aqui"**
- **4 missões osasquenses** com marcador 3D pulsante e recompensa em `R$`:
  1. *Dogão da Estação* (R$ 180)
  2. *Encomenda no Calçadão* (R$ 260)
  3. *Entrega na Autonomistas* (R$ 340)
  4. *Corrida pro Shopping União* (R$ 450)
- **Descoberta dos 7 marcos** e ranking multiplayer via `leaderstats`
- **HUD minimalista** com cartão de missão, relógio + `R$`, **minimapa circular** com nome real da rua/bairro e alternância de câmera **3ª / 1ª pessoa**

## Controles
- **PC**: `WASD` andar/dirigir • `Shift` correr • `Espaço` pular/frear • `V` câmera 1ª/3ª pessoa • `H` buzina • `E` entrar/sair do veículo
- **Mobile / Gamepad**: controles nativos do Roblox + botões adaptados via `InputContext` / `InputAction` / `PreferredInput`

## Estrutura Rojo (v7)
- `default.project.json` — Manifesto Rojo mapeando os scripts em `src/`
- `src/ReplicatedStorage/OsascoData.luau` — Marcos, ruas-chave, spawns de veículos e missões
- `src/ServerScriptService/OsascoServer.server.luau` — Economia, veículos multiplayer, buzina, iluminação noturna e progresso de missões
- `src/StarterPlayer/StarterPlayerScripts/OsascoClient.client.luau` — HUD minimalista, minimapa circular, rua atual, câmera e marcador 3D
- `data/osasco-map.json` — Dados reais pré-processados do OpenStreetMap

## Como sincronizar com Rojo
```bash
rojo serve default.project.json
```
Em seguida, conecte pelo plugin do Rojo no Roblox Studio.

## Atribuição
Dados geográficos reais: **© OpenStreetMap contributors** (ODbL).
